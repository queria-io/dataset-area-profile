import re
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

import main  # noqa: E402

PROFILES = (ROOT / "profiles.yml").read_text()


class CopyCatalogs(unittest.TestCase):
    def test_every_upstream_is_copied(self):
        # 写し忘れた参照先があると、ビルドの途中の更新でまた止まる
        data_paths = re.findall(r'DATA_PATH: "https://data\.queria\.io/datasets/queria/(\w+)/tables/"', PROFILES)
        self.assertGreater(len(data_paths), 0)
        self.assertEqual(main.upstream_names(PROFILES), data_paths)

    def test_copies_to_the_path_profiles_reads(self):
        with tempfile.TemporaryDirectory() as folder, patch("urllib.request.urlopen") as urlopen:
            urlopen.return_value.__enter__.return_value.read.return_value = b"catalog"
            main.copy_catalogs(["e_stat"], Path(folder))
            self.assertEqual((Path(folder) / "e_stat/metadata.db").read_bytes(), b"catalog")
            self.assertEqual(urlopen.call_args.args[0].full_url, "https://data.queria.io/datasets/queria/e_stat/metadata.db")


if __name__ == "__main__":
    unittest.main()
