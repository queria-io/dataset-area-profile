"""産業分類の台帳と公開表の物理列の対応を検査する。"""

import json
import unittest
from pathlib import Path

import yaml


ROOT = Path(__file__).resolve().parents[1]


class IndustryModelTest(unittest.TestCase):
    def test_industry_references(self):
        package = json.loads((ROOT / "datapackage.json").read_text())
        model_path = "semantics/industry.ossie.yaml"
        self.assertIn(model_path, package["documents"])
        model = yaml.safe_load((ROOT / model_path).read_text())
        datasets = {item["name"]: item for item in model["datasets"]}
        self.assertEqual(len(datasets), len(model["datasets"]))
        self.assertEqual(len(model["relationships"]), 3)
        refs = set()
        for relation in model["relationships"]:
            local = datasets[relation["from"]]
            master = datasets[relation["to"]]
            self.assertEqual(relation["cardinality"], "ManyToOne")
            self.assertEqual(master["source"]["identifier"], ["e_stat", "code", "industry2013"])
            self.assertEqual(relation["to_columns"], ["id"])
            self.assertEqual(master["fields"], [{"name": "id", "expression": {"sql": "id"}}])
            schema, table = local["source"]["identifier"]
            description = ROOT / "models" / schema / "mart" / f"{schema}_{table}.fdl.yml"
            declared = yaml.safe_load(description.read_text())
            key, = relation["from_columns"]
            field, = [f for f in local["fields"] if f["name"] == key]
            column = field["expression"]["sql"]
            self.assertIn(column, {c["name"] for c in declared["columns"]})
            refs.add((declared["table"], column))
        self.assertEqual(refs, {
            ("profile.facilities", "industry_code"),
            ("profile.facilities", "industry_detail_code"),
            ("profile.indicators_by_industry", "industry_code"),
        })
        dep = package["fdl:dependencies"]["e_stat"]
        self.assertEqual(dep["url"], "https://data.queria.io/datasets/queria/e_stat/")
        self.assertRegex(dep["version"], r"^=\d+\.\d+\.\d+$")
