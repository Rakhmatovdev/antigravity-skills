#!/usr/bin/env python3
"""Validate the plugin manifest, skill frontmatter, links, references, line endings, and changelog sync.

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
VERSION_RE = re.compile(r"^##\s+(\d+\.\d+\.\d+)\b", re.MULTILINE)
LF_EXTENSIONS = {".sh", ".py", ".yml", ".yaml"}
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
        if line.startswith("\t"):
            raise ValueError("YAML frontmatter must use spaces, not tabs")
        match = KEY_RE.match(line)
        if match:
            key, value = match.group(1), match.group(2).strip()
            data[key] = "" if value in {">", ">-", "|", "|-"} else value.strip("'\"")
        elif key and line[:1] == " ":
            data[key] = f"{data[key]} {line.strip()}".strip()
    return data


def collect_local_links(md_file: Path, errors: list[str]) -> set[Path]:
    resolved: set[Path] = set()
    for target in LINK_RE.findall(md_file.read_text(encoding="utf-8")):
        if target.startswith(("http://", "https://", "mailto:", "#", "file:", "customization:")):
            continue
        path = (md_file.parent / target.split("#", 1)[0]).resolve()
        if not path.exists():
            errors.append(f"{md_file.relative_to(ROOT)}: broken link -> {target}")
        else:
            resolved.add(path)
    return resolved


def check_plugin(errors: list[str]) -> str | None:
    manifest = ROOT / "plugin.json"
    try:
        data = json.loads(manifest.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        errors.append(f"plugin.json: cannot parse ({exc})")
        return None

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
    return str(data["version"]) if "version" in data else None


def check_changelog(plugin_version: str | None, errors: list[str]) -> None:
    changelog = ROOT / "CHANGELOG.md"
    if not changelog.is_file():
        errors.append("CHANGELOG.md: missing")
        return
    match = VERSION_RE.search(changelog.read_text(encoding="utf-8"))
    if not match:
        errors.append("CHANGELOG.md: no '## X.Y.Z' release heading found")
        return
    if plugin_version and match.group(1) != plugin_version:
        errors.append(f"version drift: plugin.json has {plugin_version}, CHANGELOG.md top entry is {match.group(1)}")


def check_skills(errors: list[str]) -> tuple[int, int]:
    skill_files = sorted((ROOT / "skills").glob("*/SKILL.md"))
    if not skill_files:
        errors.append("skills/: no SKILL.md files found")
    seen: set[str] = set()
    ref_count = 0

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

        linked = collect_local_links(skill_md, errors)
        refs_dir = skill_md.parent / "references"
        if refs_dir.is_dir():
            for ref in sorted(p for p in refs_dir.rglob("*") if p.is_file()):
                ref_count += 1
                if ref.resolve() not in linked:
                    errors.append(f"{ref.relative_to(ROOT)}: unlinked reference (link it from {rel})")
    return len(skill_files), ref_count


def check_rules(errors: list[str]) -> None:
    for rule in (ROOT / "rules").glob("*.md"):
        size = rule.stat().st_size
        if size > MAX_RULE_BYTES:
            errors.append(f"{rule.relative_to(ROOT)}: {size} bytes exceeds {MAX_RULE_BYTES}-byte rule cap")


def check_line_endings(errors: list[str]) -> None:
    for path in sorted(ROOT.rglob("*")):
        if ".git" in path.parts or not path.is_file() or path.suffix not in LF_EXTENSIONS:
            continue
        if b"\r\n" in path.read_bytes():
            errors.append(f"{path.relative_to(ROOT)}: contains CRLF line endings (expected LF)")


def main() -> int:
    errors: list[str] = []
    version = check_plugin(errors)
    check_changelog(version, errors)
    skill_count, ref_count = check_skills(errors)
    check_rules(errors)
    collect_local_links(ROOT / "README.md", errors)
    check_line_endings(errors)

    if errors:
        print(f"FAILED with {len(errors)} error(s):")
        for err in errors:
            print(f"  - {err}")
        return 1
    print(f"OK: plugin v{version}, {skill_count} skills, {ref_count} references, rules, links, and line endings are valid.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
