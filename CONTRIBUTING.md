# ビルドと更新

データセットの概要は [README.md](README.md) にあります。ここにはこのリポジトリでデータセットをビルド・更新する手順を書きます。

## ビルド

```bash
uv sync
scripts/build.sh   # dbt で作って fdl commit
# メモリの多い手元では災害の重なりの計算の上限を上げられる (既定は 4 スレッド・10GB)
AREA_PROFILE_HAZARD_THREADS=8 AREA_PROFILE_HAZARD_MEMORY_LIMIT=40GB scripts/build.sh
```

GitHub Actions の Sync が毎月 4 日（area_stats の翌日）に作り直します。

災害区域の集計は、DuckDB の spatial 拡張を用意してから `uv run --frozen python -m unittest discover -s tests` で検証できます。
