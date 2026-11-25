import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import generate_plugin_skill as gen

SAMPLE = (
    "# DesignFoundation — AI Agent Instructions\n"
    "\n"
    "> This file mirrors the verified API reference in `CLAUDE.md`...\n"
    "\n"
    "## The Rule\n"
    "\n"
    "**Never build UI components that DesignFoundation already provides.**\n"
)

class TestGenerateReference(unittest.TestCase):
    def test_drops_title_and_mirror_notice(self):
        out = gen.generate_reference(SAMPLE)
        self.assertNotIn("AI Agent Instructions", out)
        self.assertNotIn("This file mirrors", out)

    def test_keeps_first_real_section(self):
        out = gen.generate_reference(SAMPLE)
        self.assertIn("## The Rule", out)
        self.assertIn("Never build UI components that DesignFoundation already provides.", out)

    def test_starts_with_generated_header(self):
        out = gen.generate_reference(SAMPLE)
        self.assertTrue(out.startswith("<!-- GENERATED FILE"))

    def test_raises_on_missing_heading(self):
        with self.assertRaises(ValueError):
            gen.generate_reference("# Title\n\nNo heading here.\n")

if __name__ == "__main__":
    unittest.main()
