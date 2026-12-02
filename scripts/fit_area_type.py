"""町丁目の地域類型のモデルを fit し、reference/area_type/<名前>.json に書く。

国勢調査が新しくなったときか、手法を変えたときだけ手で実行する。毎月の Sync は実行しない
(Sync は JSON を読んで dbt の SQL で predict するだけ。models/profile/mart/profile_small_area_type.sql)。

    uv run --group fit python scripts/fit_area_type.py census2020-v1
    uv run --group fit python scripts/fit_area_type.py census2020-v1 --reuse   # 前回の入力 (.fit/) を使う

手順 (README.md の「地域類型」):
1. dbt で profile_area_type_features を手元の一時カタログに作る (predict と同じ SQL を通す)
2. 標準化して主成分分析をし、固有値が 1 以上の主成分を使う
3. 主成分の上で混合ガウスモデルを当てはめる。類型の数は ICL (BIC に所属のあいまいさの罰則を足した値) が
   最小になる数にする。大分類の中も同じ規則で分けるかどうかを決める
4. データを半分に分けて同じ手順で作り、分類の一致度 (調整ランド指数) を記録する
"""

import json
import os
import sys
import shutil
from datetime import datetime, timezone
from pathlib import Path

import duckdb
import numpy as np
from dbt.cli.main import dbtRunner
from sklearn.decomposition import PCA
from sklearn.metrics import adjusted_rand_score
from sklearn.mixture import GaussianMixture
from sklearn.preprocessing import StandardScaler

SEED = 0
GROUP_RANGE = range(2, 13)
TYPE_RANGE = range(1, 7)
CHECK_ROWS = 50

# 指標の日本語名。類型の説明 (多い・少ない指標) に使う
LABELS = {
    "age_0_14": "0〜14歳",
    "age_15_24": "15〜24歳",
    "age_25_44": "25〜44歳",
    "age_45_64": "45〜64歳",
    "age_65_74": "65〜74歳",
    "age_75_over": "75歳以上",
    "household_single": "単身世帯",
    "household_couple_child": "夫婦と子の世帯",
    "household_couple_only": "夫婦のみの世帯",
    "household_rest": "その他の世帯",
    "tenure_owned": "持ち家",
    "tenure_private_rent": "民営借家",
    "tenure_rest": "公営・給与住宅など",
    "building_detached": "一戸建",
    "building_apartment_low": "共同住宅1・2階",
    "building_apartment_mid": "共同住宅3〜5階",
    "building_apartment_high": "共同住宅6階以上",
    "building_rest": "長屋建など",
    "industry_primary": "農林漁業",
    "industry_construction_manufacturing": "建設・製造業",
    "industry_knowledge": "情報・金融・専門職",
    "industry_retail_service": "小売・飲食・生活サービス",
    "industry_health": "医療・福祉",
    "industry_rest": "その他の産業",
    "with_65_over": "65歳以上のいる世帯",
    "self_employed": "自営業主",
    "non_working_household": "就業者のいない世帯",
    "log_population_density": "人口密度",
    "log_station_distance": "駅からの距離",
}


def build_features(work: Path, reuse: bool) -> tuple[list[str], np.ndarray, list[str], np.ndarray]:
    """dbt で入力を work のカタログに作り、町丁目 × 指標の行列と、照合に使う地価 (対数) を返す。
    reuse のときは前回作ったカタログを読み直す (dbt を実行しない)。"""
    os.environ["FDL_WORKING"] = str(work / "work.sqlite")
    os.environ["FDL_DATA_PATH"] = str(work / "data") + "/"
    if not reuse:
        shutil.rmtree(work, ignore_errors=True)
        work.mkdir(parents=True)
        dbt = dbtRunner()
        for args in (["deps"], ["run", "-s", "+profile_area_type_features", "--vars", "{area_type_fit: true}"]):
            if not dbt.invoke(args).success:
                raise SystemExit(f"dbt {args[0]} failed")
    con = duckdb.connect()
    con.execute("INSTALL ducklake; INSTALL sqlite; LOAD ducklake; LOAD sqlite")
    con.execute(f"ATTACH 'ducklake:sqlite:{work / 'work.sqlite'}' AS w (DATA_PATH '{work / 'data'}/')")
    features = [r[0] for r in con.execute(
        "SELECT DISTINCT feature FROM w.profile.area_type_features ORDER BY feature"
    ).fetchall()]
    columns = ", ".join(f"max(value) FILTER (WHERE feature = '{f}')" for f in features)
    rows = con.execute(f"""
        SELECT f.key_code, ln(s.residential_price_median) AS log_price, {columns}
        FROM w.profile.area_type_features f
        JOIN w.profile.small_area s USING (key_code)
        GROUP BY f.key_code, s.residential_price_median
        ORDER BY f.key_code
    """).fetchall()
    keys = [r[0] for r in rows]
    price = np.array([np.nan if r[1] is None else r[1] for r in rows], dtype=float)
    x = np.array([r[2:] for r in rows], dtype=float)
    return keys, x, features, price


def icl(gmm: GaussianMixture, z: np.ndarray) -> float:
    """ICL = BIC + 2 × 所属確率のエントロピー。小さいほど良い。類型が重なるほど大きくなる (Biernacki ほか 2000)。"""
    p = gmm.predict_proba(z)
    return gmm.bic(z) - 2 * float((p * np.log(np.clip(p, 1e-300, 1))).sum())


def fit_best(z: np.ndarray, ns: range) -> tuple[GaussianMixture, dict[int, float]]:
    scores = {}
    models = {}
    for n in ns:
        if n > len(z) // 50:
            break
        models[n] = GaussianMixture(n, covariance_type="full", random_state=SEED, n_init=3).fit(z)
        scores[n] = icl(models[n], z)
    best = min(scores, key=scores.get)
    return models[best], scores


def gaussian(gmm: GaussianMixture, i: int, weight: float) -> dict:
    return {
        "weight": float(weight),
        "mean": gmm.means_[i].tolist(),
        "precisions_cholesky": gmm.precisions_cholesky_[i].tolist(),
    }


def probabilities(z: np.ndarray, level1: GaussianMixture, level2: list[GaussianMixture]) -> np.ndarray:
    """類型ごとの確率 = 大分類の確率 × 大分類の中の確率。列は types の順。"""
    p1 = level1.predict_proba(z)
    return np.hstack([p1[:, [g]] * m.predict_proba(z) for g, m in enumerate(level2)])


def main(name: str, reuse: bool) -> None:
    root = Path(__file__).resolve().parent.parent
    os.chdir(root)
    keys, x, features, price = build_features(root / ".fit", reuse)
    print(f"{len(keys)} small areas, {len(features)} features", file=sys.stderr)

    scaler = StandardScaler().fit(x)
    xs = scaler.transform(x)
    pca = PCA(random_state=SEED).fit(xs)
    k = int((pca.explained_variance_ > 1).sum())
    z = pca.transform(xs)[:, :k]

    level1, group_scores = fit_best(z, GROUP_RANGE)
    # 大分類の番号は、町丁目の多い順に振り直す
    g_raw = level1.predict(z)
    order = np.argsort(-np.bincount(g_raw, minlength=level1.n_components), kind="stable")
    level2 = []
    groups = []
    types = []
    type_scores = {}
    for gi, g in enumerate(order, start=1):
        zg = z[g_raw == g]
        sub, scores = fit_best(zg, TYPE_RANGE)
        s_raw = sub.predict(zg)
        s_order = np.argsort(-np.bincount(s_raw, minlength=sub.n_components), kind="stable")
        sub = reorder(sub, s_order)
        level2.append(sub)
        type_scores[gi] = scores
        groups.append({"id": gi, **gaussian(level1, g, level1.weights_[g])})
        for si in range(sub.n_components):
            types.append({"id": len(types) + 1, "group": gi, **gaussian(sub, si, sub.weights_[si])})
    level1 = reorder(level1, order)

    p = probabilities(z, level1, level2)
    label = p.argmax(1)
    # 類型の特徴は、標準化した指標の類型ごとの平均 (全国平均から標準偏差いくつ分離れているか) で見る
    for t in types:
        members = label == t["id"] - 1
        profile = xs[members].mean(0)
        idx = np.argsort(-profile)
        t["areas"] = int(members.sum())
        t["high"] = [{"feature": features[i], "label": LABELS[features[i]], "z": round(float(profile[i]), 2)} for i in idx[:4]]
        t["low"] = [{"feature": features[i], "label": LABELS[features[i]], "z": round(float(profile[i]), 2)} for i in idx[::-1][:3]]
        t["label"] = "・".join(h["label"] for h in t["high"][:3]) + "が多い"
        t["name"] = None  # 人が見て reference/area_type/<名前>.json に書き入れる (無いときは label を使う)

    # 照合: 入力に使っていない地価 (住宅地) の差のうち、類型で説明できる割合 (相関比 η²)
    y = price
    ok = np.isfinite(y)
    eta2 = between_share(y[ok], label[ok])

    # 安定性: 半分ずつで同じ数の類型を作り、全体を分類して一致度を測る
    rng = np.random.default_rng(SEED)
    idx = rng.permutation(len(z))
    a, b = idx[: len(z) // 2], idx[len(z) // 2 :]
    n1 = level1.n_components
    ari = adjusted_rand_score(
        GaussianMixture(n1, random_state=SEED, n_init=3).fit(z[a]).predict(z),
        GaussianMixture(n1, random_state=SEED, n_init=3).fit(z[b]).predict(z),
    )

    check = rng.choice(len(z), CHECK_ROWS, replace=False)
    model = {
        "name": name,
        "census_year": 2020,
        "fitted_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "method": "clr・ロジット・対数 → 標準化 → 主成分分析 (固有値 1 以上) → 混合ガウスモデル 2 段 (数は ICL が最小)",
        "small_areas": len(keys),
        "features": [
            {"name": f, "label": LABELS[f], "mean": float(m), "scale": float(s)}
            for f, m, s in zip(features, scaler.mean_, scaler.scale_)
        ],
        "components": pca.components_[:k].tolist(),
        "explained_variance_ratio": round(float(pca.explained_variance_ratio_[:k].sum()), 4),
        "groups": groups,
        "types": types,
        "evaluation": {
            "icl_groups": {str(n): round(s) for n, s in group_scores.items()},
            "icl_types": {str(g): {str(n): round(s) for n, s in sc.items()} for g, sc in type_scores.items()},
            "group_stability_ari": round(float(ari), 3),
            "residential_land_price_eta2": round(float(eta2), 3),
            "median_probability": round(float(np.median(p.max(1))), 3),
        },
        # predict の SQL が同じ結果を出すかを dbt のテストで確かめる町丁目
        "check": [
            {"key_code": keys[i], "type": int(label[i]) + 1, "probability": round(float(p[i].max()), 6)}
            for i in sorted(check, key=lambda i: keys[i])
        ],
    }
    out = root / "reference" / "area_type" / f"{name}.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(model, ensure_ascii=False, indent=1) + "\n")
    print(json.dumps(model["evaluation"], ensure_ascii=False, indent=1), file=sys.stderr)
    print(out, file=sys.stderr)


def reorder(gmm: GaussianMixture, order: np.ndarray) -> GaussianMixture:
    """成分の並びを order の順に入れ替える。"""
    gmm.weights_ = gmm.weights_[order]
    gmm.means_ = gmm.means_[order]
    gmm.covariances_ = gmm.covariances_[order]
    gmm.precisions_cholesky_ = gmm.precisions_cholesky_[order]
    gmm.precisions_ = gmm.precisions_[order]
    return gmm


def between_share(y: np.ndarray, g: np.ndarray) -> float:
    means = np.bincount(g, weights=y) / np.maximum(np.bincount(g), 1)
    return float(((means[g] - y.mean()) ** 2).sum() / ((y - y.mean()) ** 2).sum())


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if a != "--reuse"]
    if len(args) != 1:
        raise SystemExit("usage: fit_area_type.py <model name, e.g. census2020-v1> [--reuse]")
    main(args[0], "--reuse" in sys.argv)
