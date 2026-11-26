import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_desktop_skill_zip as bz

class TestBuildDesktopSkillZip(unittest.TestCase):
    def test_zip_contains_exactly_skill_md_and_reference_md(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "design-foundation-skill.zip"
            result = bz.build_zip(out)
            self.assertEqual(result, out)
            self.assertTrue(zipfile.is_zipfile(out))
            with zipfile.ZipFile(out) as zf:
                names = set(zf.namelist())
            self.assertEqual(
                names,
                {"design-foundation/SKILL.md", "design-foundation/reference.md"},
            )

if __name__ == "__main__":
    unittest.main()
