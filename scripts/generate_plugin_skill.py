#!/usr/bin/env python3
"""
Generates skills/design-foundation/reference.md from AGENTS.md for the
DesignFoundation Claude Code plugin. AGENTS.md is already the public-safe,
CI-compiled mirror of CLAUDE.md's API reference — this script never reads
CLAUDE.md directly. Do not hand-edit reference.md; it is overwritten on
every run.

Usage:
  python3 scripts/generate_plugin_skill.py            regenerate reference.md
  python3 scripts/generate_plugin_skill.py --check    exit 1 if reference.md
                                                        is stale vs AGENTS.md
"""
from __future__ import annotations

import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
SOURCE = REPO_ROOT / "AGENTS.md"
OUTPUT = REPO_ROOT / "skills" / "design-foundation" / "reference.md"

GENERATED_HEADER = (
    "<!-- GENERATED FILE — do not edit directly.\n"
    "     Source: AGENTS.md\n"
    "     Regenerate: python3 scripts/generate_plugin_skill.py -->\n\n"
    "# DesignFoundation Component Reference\n\n"
)


def generate_reference(agents_md_text: str) -> str:
    lines = agents_md_text.splitlines()
    for i, line in enumerate(lines):
        if line.startswith("## "):
            body = "\n".join(lines[i:]).rstrip() + "\n"
            return GENERATED_HEADER + body
    raise ValueError("AGENTS.md has no '## ' heading to start the reference from")


def main(argv: list[str] | None = None) -> int:
    argv = sys.argv[1:] if argv is None else argv
    try:
        new_content = generate_reference(SOURCE.read_text())
    except ValueError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1

    if "--check" in argv:
        current = OUTPUT.read_text() if OUTPUT.exists() else ""
        if current != new_content:
            print(
                f"error: {OUTPUT} is stale — run "
                "`python3 scripts/generate_plugin_skill.py` to regenerate",
                file=sys.stderr,
            )
            return 1
        print(f"{OUTPUT} is up to date")
        return 0

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(new_content)
    print(f"wrote {OUTPUT}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
