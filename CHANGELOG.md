# Changelog

## 2.1.0 — 2026-12-29

### Added
- `testing-quality-assurance` skill: test strategy, determinism, per-language toolchains, Playwright E2E, coverage, and flaky-test triage.
- `security-code-review` skill: threat model, OWASP-focused checklist, per-language scanners, and a findings report format.
- Ready-to-use templates (`skills/*/references/`): CSS design tokens, Flutter Material 3 theme, hardened Dockerfiles, GitHub Actions CI, SQL data-quality checks, and a fixed-timestep game loop with object pool.
- `scripts/validate_plugin.py` and a `validate` GitHub Actions workflow (manifest, frontmatter, links, rule size, shellcheck).
- `.gitattributes` for consistent line endings across Windows, macOS, and Linux.

### Changed
- Installers no longer delete an existing non-git folder: it is moved to a timestamped backup. Both installers check for git, support `AGY_SKILLS_REF` / `AGY_SKILLS_TARGET`, and fail on git errors.
- `plugin.json`: version 2.1.0, author and repository metadata.

## 2.0.0 — 2026-12-29

### Added
- `devops-os-infrastructure`, `bi-data-analytics`, `game-development`, and `desktop-app-engineering` skills, plus domain rules in `rules/AGENTS.md`.

## 1.0.0 — 2026-12-29

### Added
- Global rule, `frontend-ui-craft`, `backend-api-architecture`, and `polyglot-lang-idioms` skills.
