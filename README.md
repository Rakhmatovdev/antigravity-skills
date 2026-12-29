# antigravity-skills

[![validate](https://github.com/Rakhmatovdev/antigravity-skills/actions/workflows/validate.yml/badge.svg)](https://github.com/Rakhmatovdev/antigravity-skills/actions/workflows/validate.yml)

Global senior engineering standards, UI/UX craft, and specialist agent skills (`fullstack-engineering`) for **Google Antigravity**, **OpenAI Codex CLI**, and **Claude Code**. Install once from a single Git checkout and every project on the machine shares the same rules and skills.

---

## What's inside

| Component | Path | Purpose |
| :--- | :--- | :--- |
| **Global always-on rule** | `rules/AGENTS.md` | Premium UI tokens and states, strict typing across 6 languages, security, domain practices, and mandatory verification (`lint` / `analyze` / `test`). |
| **Frontend & Flutter UI** | `skills/frontend-ui-craft` | Web (HTML, modern CSS, Tailwind, JS/TS, React, Next.js, Vue) and Flutter UI/UX: tokens, states, responsiveness, accessibility. |
| **Backend & APIs** | `skills/backend-api-architecture` | Layered architecture, boundary validation, DB transactions and indexing, timeouts, BOLA/IDOR protection for Node.js, Python, Java, Rust. |
| **Language idioms** | `skills/polyglot-lang-idioms` | Modern idioms and toolchains for JS/TS, Node.js 24+, Python 3.11+, Java 17/21+, Dart 3/Flutter, Rust. |
| **Testing & QA** | `skills/testing-quality-assurance` | Test strategy, deterministic tests, per-language toolchains, Playwright E2E, coverage, flaky-test triage. |
| **Security review** | `skills/security-code-review` | Threat model, OWASP-focused checklist, dependency/secret/container scanners, findings report format. |
| **DevOps & OS** | `skills/devops-os-infrastructure` | Rootless multi-stage Docker, Compose/Kubernetes probes, CI/CD, Linux/Windows diagnostics, TLS, observability. |
| **BI & data analytics** | `skills/bi-data-analytics` | Data grain and quality audits, dimensional modeling, analytical SQL, Polars/Pandas, executive dashboards. |
| **Game development** | `skills/game-development` | Fixed-timestep physics, ECS, zero-GC 60–120+ FPS optimization, game feel (WebGL/Canvas, Flame, Bevy, Godot, Unity). |
| **Desktop apps** | `skills/desktop-app-engineering` | Keyboard-first desktop UX, non-blocking threads/isolates, SQLite WAL, IPC security, installers (Tauri, Flutter, Electron, Qt, JavaFX). |

### Ready-to-use templates (all 9 skills)

| Template | Path |
| :--- | :--- |
| CSS design tokens (light/dark, `oklch`, reduced motion) | [`design-tokens.css`](skills/frontend-ui-craft/references/design-tokens.css) |
| Flutter Material 3 theme + semantic `ThemeExtension` | [`flutter_theme.dart`](skills/frontend-ui-craft/references/flutter_theme.dart) |
| API error envelope (Node/Zod, FastAPI, Spring, Axum) | [`api-error-envelope.md`](skills/backend-api-architecture/references/api-error-envelope.md) |
| Strict language configs (`tsconfig`, `pyproject`, `Cargo`, `analysis_options`) | [`project-configs.md`](skills/polyglot-lang-idioms/references/project-configs.md) |
| Playwright E2E config (CI retries, traces, desktop + mobile) | [`playwright.config.ts`](skills/testing-quality-assurance/references/playwright.config.ts) |
| HTTP security headers, `__Host-` cookies, Nginx & Caddy | [`secure-headers.md`](skills/security-code-review/references/secure-headers.md) |
| Hardened Dockerfiles (Node.js, Python/uv, Rust) | [`dockerfiles.md`](skills/devops-os-infrastructure/references/dockerfiles.md) |
| GitHub Actions CI (Node, Python, Rust, Flutter, Java) | [`github-actions-ci.yml`](skills/devops-os-infrastructure/references/github-actions-ci.yml) |
| SQL data-quality audit | [`data-quality-checks.sql`](skills/bi-data-analytics/references/data-quality-checks.sql) |
| Fixed-timestep game loop + object pool (TypeScript) | [`fixed-timestep-loop.ts`](skills/game-development/references/fixed-timestep-loop.ts) |
| SQLite WAL, atomic write (Rust), Electron & Tauri v2 IPC | [`sqlite-wal-and-ipc.md`](skills/desktop-app-engineering/references/sqlite-wal-and-ipc.md) |

### Invoking skills

Skills activate automatically when a task matches their description, and the global rule is always active. To trigger a skill manually in chat, search by skill name (not the plugin name):

`/frontend-ui-craft` · `/backend-api-architecture` · `/polyglot-lang-idioms` · `/testing-quality-assurance` · `/security-code-review` · `/devops-os-infrastructure` · `/bi-data-analytics` · `/game-development` · `/desktop-app-engineering`

---

## Install (global — Antigravity, Codex & Claude Code)

**Windows (PowerShell)**

```powershell
irm https://raw.githubusercontent.com/Rakhmatovdev/antigravity-skills/main/install.ps1 | iex
```

**Linux / macOS**

```bash
curl -fsSL https://raw.githubusercontent.com/Rakhmatovdev/antigravity-skills/main/install.sh | bash
```

What gets wired up automatically from the single checkout at `~/.gemini/config/plugins/fullstack-engineering`:

| Agent | Skills location | Always-on global rule |
| :--- | :--- | :--- |
| **Google Antigravity** | `~/.gemini/config/plugins/fullstack-engineering/skills/` | `rules/AGENTS.md` |
| **OpenAI Codex CLI** *(+ open standard)* | `~/.agents/skills/<skill>` *(linked)* | `~/.codex/AGENTS.md` *(managed block)* |
| **Claude Code** | `~/.claude/skills/<skill>` *(linked)* | `~/.claude/CLAUDE.md` *(managed block)* |

The installers are idempotent: re-run them to update. Existing non-linked skill folders are moved to `.skill-backups/` instead of being deleted, and personal notes outside the `<!-- fullstack-engineering:start/end -->` markers in `AGENTS.md` / `CLAUDE.md` are preserved.

| Variable | Default | Purpose |
| :--- | :--- | :--- |
| `AGY_SKILLS_REF` | `main` | Branch or tag to install (for example `v2.2.0`). |
| `AGY_SKILLS_TARGET` | `~/.gemini/config/plugins/fullstack-engineering` | Git checkout directory. |
| `AGY_SKILLS_AGENTS` | `all` | Comma-separated targets: `all`, `antigravity`, `codex`, `claude`. |
| `AGY_SKILLS_COPY` | `0` | Set to `1` to copy skill folders instead of symlinking / NTFS junctions *(useful if a desktop UI ignores linked folders)*. |

**Manual install**

```bash
git clone https://github.com/Rakhmatovdev/antigravity-skills.git ~/.gemini/config/plugins/fullstack-engineering
```

## Install into one project only

```bash
git clone https://github.com/Rakhmatovdev/antigravity-skills.git .agents
```

## Update

```bash
git -C ~/.gemini/config/plugins/fullstack-engineering pull --ff-only
```

To refresh the managed rule block in `~/.codex/AGENTS.md` and `~/.claude/CLAUDE.md` after updating `rules/AGENTS.md`, re-run the installer.

## Uninstall

Remove only the links and managed rule block (safe to run manually):

- **Linux / macOS:** delete symlinks in `~/.agents/skills/` and `~/.claude/skills/` that point to `fullstack-engineering/skills/*`, remove the `<!-- fullstack-engineering:start/end -->` block from `~/.codex/AGENTS.md` and `~/.claude/CLAUDE.md`, then remove `~/.gemini/config/plugins/fullstack-engineering`.
- **Windows (PowerShell):** remove junctions with `[IO.Directory]::Delete($path)` (do not use `Remove-Item -Recurse` on a junction in Windows PowerShell 5.1), delete the managed block from `AGENTS.md`/`CLAUDE.md`, then remove `$HOME\.gemini\config\plugins\fullstack-engineering`.

## Contributing

1. Add or edit a skill in `skills/<kebab-case-name>/SKILL.md` (frontmatter `name` must match the folder).
2. Put bulky examples in `skills/<name>/references/` and link them from `SKILL.md`.
3. Run `python scripts/validate_plugin.py` before committing; CI runs the same check.
4. Record the change in [CHANGELOG.md](CHANGELOG.md).
