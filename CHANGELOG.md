# Changelog

## 2.3.0 — 2026-12-29

### Added
- Starter reference templates for the remaining 5 skills so **all 9 skills** ship with copy-paste production assets:
  - `backend-api-architecture/references/api-error-envelope.md` (Node.js/Zod, Python/FastAPI, Java/Spring `ProblemDetail`, Rust/Axum)
  - `desktop-app-engineering/references/sqlite-wal-and-ipc.md` (SQLite WAL pragmas, Rust atomic write, Electron `contextBridge`, Tauri v2 capability)
  - `security-code-review/references/secure-headers.md` (HTTP security headers, `__Host-` cookie flags, Nginx, Caddy)
  - `testing-quality-assurance/references/playwright.config.ts` (CI-ready Playwright E2E config)
  - `polyglot-lang-idioms/references/project-configs.md` (strict `tsconfig.json`, `pyproject.toml`, `Cargo.toml` lints, `analysis_options.yaml`)
- Testing & Security expectations added to `rules/AGENTS.md`.
- Validator checks for version drift (`plugin.json` vs `CHANGELOG.md`), unlinked `references/` files, frontmatter tabs, and LF line endings on `.sh` / `.py` / `.yml` / `.yaml`.
- CI now also runs `py_compile`, `bash -n install.sh`, and a `pwsh` AST syntax check on `install.ps1`.
- Quick slash-command reference and uninstall guide in `README.md`.

### Changed
- Updated `actions/checkout` to `v7` inside `skills/devops-os-infrastructure/references/github-actions-ci.yml`.
- Fixed `shellcheck` warnings in `install.sh` and bumped CI workflow actions to `v7` (eliminates Node 20 deprecation warnings).

## 2.2.0 — 2026-12-29

### Added
- Multi-agent support in `install.ps1` and `install.sh` from a single Git checkout:
  - **Google Antigravity:** `~/.gemini/config/plugins/fullstack-engineering`
  - **OpenAI Codex CLI (and open standard tools):** links skills into `~/.agents/skills/` and syncs a managed block into `~/.codex/AGENTS.md`.
  - **Claude Code:** links skills into `~/.claude/skills/` and syncs a managed block into `~/.claude/CLAUDE.md`.
- Managed rule markers (`<!-- fullstack-engineering:start -->` / `end`) preserve any personal instructions written outside the block.
- `AGY_SKILLS_AGENTS` (`all`, `antigravity`, `codex`, `claude`) and `AGY_SKILLS_COPY=1` (copy instead of symlinks/junctions) installer options.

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
