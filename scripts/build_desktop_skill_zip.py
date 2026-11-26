#!/usr/bin/env python3
"""
Packages skills/design-foundation/ (SKILL.md + reference.md) into a zip a
person can upload manually to Claude Desktop/claude.ai under
Settings -> Capabilities -> Skills. No commands/agent go in this zip —
Desktop only supports the standalone Skill format.

Usage: python3 scripts/build_desktop_skill_zip.py [output_path]
  Default output_path: build/design-foundation-skill.zip
"""
from __future__ import annotations

import sys
import zipfile
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
SKILL_DIR = REPO_ROOT / "skills" / "design-foundation"
DEFAULT_OUTPUT = REPO_ROOT / "build" / "design-foundation-skill.zip"


def build_zip(output_path: Path) -> Path:
    output_path.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(output_path, "w", zipfile.ZIP_DEFLATED) as zf:
        for name in ("SKILL.md", "reference.md"):
            zf.write(SKILL_DIR / name, arcname=f"design-foundation/{name}")
    return output_path


def main(argv: list[str] | None = None) -> int:
    argv = sys.argv[1:] if argv is None else argv
    output_path = Path(argv[0]) if argv else DEFAULT_OUTPUT
    build_zip(output_path)
    print(f"wrote {output_path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
