"""災害の集計を DuckDB の小さな入力で検査する。"""

import unittest
from pathlib import Path

import duckdb
import jinja2


class HazardZoningTest(unittest.TestCase):
    def test_coverage_and_shares(self):
        macro = Path(__file__).resolve().parents[1] / "macros" / "hazard_zoning.sql"
        env = jinja2.Environment(extensions=["jinja2.ext.do"], undefined=jinja2.StrictUndefined)
        sql = env.from_string(macro.read_text()).make_module({"ref": str})
        with duckdb.connect() as db:
            db.execute("""
                install spatial;
                load spatial;
                create table units as
                select *, 140.0 longitude, 36.0 latitude, 100.0 unit_area
                from (values ('a', '01', '01101'), ('b', '01', '01101'),
                             ('c', '01', null), ('d', null, null)) u(unit_id, prefecture_code, city_code);
                create table stg_e_stat_census_municipality_2025 as
                select '01100' parent_area, 'ward' area_level;
                create table hazard_coverage as
                from (values ('01', 'tsunami'), ('01101', 'tsunami'), ('01100', 'use_district'))
                    c(area_code, layer);
                create table pieces as
                select *, null::integer code, null::double floor_area_ratio,
                    null::double building_coverage_ratio
                from (values ('a', 'share', 'tsunami', 50, null, null),
                             ('a', 'class', 'tsunami', 50, 1, 3),
                             ('b', 'share', 'use_district', 25, null, null),
                             ('d', 'share', 'flood', 30, null, null))
                    p(unit_id, kind, layer, area, depth_min_m, depth_max_m);
                create table stg_gsi_emergency_evacuation_site (
                    longitude double, latitude double, for_flood boolean, for_tsunami boolean
                );
            """)
            query = f"with {sql.hazard_zoning_ctes('units', 'pieces')} {sql.hazard_zoning_columns()}"
            rows = db.execute(f"""
                select unit_id, flood_share, tsunami_share, tsunami_depth_max_m, use_district_share
                from ({query}) order by unit_id
            """).fetchall()
        self.assertEqual(rows, [
            ("a", 0, 0.5, 3, 0),
            ("b", 0, 0, 0, 0.25),
            ("c", 0, 0, 0, None),
            ("d", 0.3, None, None, None),
        ])
