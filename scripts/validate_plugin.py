#!/usr/bin/env python3
"""Validate the plugin manifest, skill frontmatter, local links, and rule size.

Usage: python scripts/validate_plugin.py   (exit code 1 on any error)
Standard library only, so it runs anywhere Python 3.9+ is available.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ALLOWED_PLUGIN_FIELDS = {
    "name", "description", "logo", "suggestedPrompts", "displayName",
    "version", "author", "homepage", "repository", "disabled",
}
KEBAB_RE = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")
LINK_RE = re.compile(r"\]\(([^)\s]+)\)")
KEY_RE = re.compile(r"^([A-Za-z_][\w-]*):\s*(.*)$")
MAX_RULE_BYTES = 24_000
DESCRIPTION_RANGE = (40, 1024)


def parse_frontmatter(text: str) -> dict[str, str]:
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        raise ValueError("missing opening '---' frontmatter delimiter")
    end = next((i for i in range(1, len(lines)) if lines[i].strip() == "---"), None)
    if end is None:
        raise ValueError("missing closing '---' frontmatter delimiter")

    data: dict[str, str] = {}
    key: str | None = None
    for line in lines[1:end]:
        match = KEY_RE.match(line)
        if match:
            key, value = match.group(1), match.group(2).strip()
            data[key] = "" if value in {">", ">-", "|", "|-"} else value.strip("'\"")
        elif key and line[:1] in {" ", "\t"}:
            data[key] = f"{data[key]} {line.strip()}".strip()
    return data


def check_links(md_file: Path, errors: list[str]) -> None:
    for target in LINK_RE.findall(md_file.read_text(encoding="utf-8")):
        if target.startswith(("http://", "https://", "mailto:", "#", "file:", "customization:")):
            continue
        path = (md_file.parent / target.split("#", 1)[0]).resolve()
        if not path.exists():
            errors.append(f"{md_file.relative_to(ROOT)}: broken link -> {target}")


def check_plugin(errors: list[str]) -> None:
    manifest = ROOT / "plugin.json"
    try:
        data = json.loads(manifest.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        errors.append(f"plugin.json: cannot parse ({exc})")
        return

    unknown = set(data) - ALLOWED_PLUGIN_FIELDS
    if unknown:
        errors.append(f"plugin.json: unknown top-level fields {sorted(unknown)} (silently ignored by loader)")
    if not KEBAB_RE.match(str(data.get("name", ""))):
        errors.append("plugin.json: 'name' must be lowercase kebab-case")
    if not data.get("description"):
        errors.append("plugin.json: 'description' is required")
    logo = data.get("logo")
    if logo and not (ROOT / logo).is_file():
        errors.append(f"plugin.json: logo file not found: {logo}")
    prompts = data.get("suggestedPrompts", [])
    if len(prompts) > 3:
        errors.append("plugin.json: only the first 3 suggestedPrompts are shown")


def check_skills(errors: list[str]) -> int:
    skill_files = sorted((ROOT / "skills").glob("*/SKILL.md"))
    if not skill_files:
        errors.append("skills/: no SKILL.md files found")
    seen: set[str] = set()
    for skill_md in skill_files:
        rel = skill_md.relative_to(ROOT)
        try:
            meta = parse_frontmatter(skill_md.read_text(encoding="utf-8"))
        except ValueError as exc:
            errors.append(f"{rel}: {exc}")
            continue

        name, description = meta.get("name", ""), meta.get("description", "")
        if not KEBAB_RE.match(name):
            errors.append(f"{rel}: 'name' must be lowercase kebab-case")
        if name != skill_md.parent.name:
            errors.append(f"{rel}: name '{name}' must match directory '{skill_md.parent.name}'")
        if name in seen:
            errors.append(f"{rel}: duplicate skill name '{name}'")
        seen.add(name)
        low, high = DESCRIPTION_RANGE
        if not low <= len(description) <= high:
            errors.append(f"{rel}: description length {len(description)} outside {low}-{high}")
        check_links(skill_md, errors)
    return len(skill_files)


def check_rules(errors: list[str]) -> None:
    for rule in (ROOT / "rules").glob("*.md"):
        size = rule.stat().st_size
        if size > MAX_RULE_BYTES:
            errors.append(f"{rule.relative_to(ROOT)}: {size} bytes exceeds {MAX_RULE_BYTES}-byte rule cap")


def main() -> int:
    errors: list[str] = []
    check_plugin(errors)
    count = check_skills(errors)
    check_rules(errors)
    check_links(ROOT / "README.md", errors)

    if errors:
        print(f"FAILED with {len(errors)} error(s):")
        for err in errors:
            print(f"  - {err}")
        return 1
    print(f"OK: plugin.json, {count} skills, rules, and links are valid.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
