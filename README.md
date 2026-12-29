# antigravity-skills

Global Senior/Principal Engineering Standards, UI/UX Craft, and Specialist Agent Skills plugin (`fullstack-engineering`) for **Google Antigravity** (compatible with `.agents/skills` workflows).

---

## Included Global Rule & 7 Specialist Skills

| Component | Path | Purpose |
| :--- | :--- | :--- |
| **Global Always-On Rule** | `rules/AGENTS.md` | Enforces premium UI tokens/states, strict typing across 6 languages, security, domain best practices, and mandatory verification (`lint`/`analyze`/`test`) across all projects. |
| **Frontend & Flutter UI** | `skills/frontend-ui-craft/SKILL.md` | Studio-grade Web (HTML, modern CSS, Tailwind, JS/TS, React, Next.js, Vue) & Flutter UI/UX, tokens, states, responsiveness, and accessibility. |
| **Backend & API Architecture** | `skills/backend-api-architecture/SKILL.md` | Layered backend architecture, strict boundary validation, DB indexing/transactions, timeouts, and BOLA/IDOR security for Node.js, Python, Java & Rust. |
| **Polyglot Language Idioms** | `skills/polyglot-lang-idioms/SKILL.md` | Modern production idioms and verification toolchains for **JS/TS, Node.js (v24+), Python (3.11+), Java (17/21+), Dart 3/Flutter, and Rust**. |
| **DevOps & OS Infrastructure** | `skills/devops-os-infrastructure/SKILL.md` | Hardened multi-stage rootless Dockerfiles, Compose/Kubernetes probes, GitHub/GitLab CI/CD, Linux & Windows OS diagnostics, TLS, and observability. |
| **BI & Data Analytics** | `skills/bi-data-analytics/SKILL.md` | Data grain & quality audits, Star/Snowflake DWH modeling, high-performance analytical SQL (PostgreSQL, ClickHouse, DuckDB, BigQuery), Polars/Pandas, and executive BI dashboards. |
| **Game Development (2D/3D)** | `skills/game-development/SKILL.md` | Fixed-timestep physics, ECS architecture, 60–120+ FPS zero-GC optimization (Object Pooling, Spatial Grid/Quadtree), and game feel across WebGL/Canvas, Flame, Bevy, Godot & Unity. |
| **Desktop App Engineering** | `skills/desktop-app-engineering/SKILL.md` | Native keyboard-first desktop UX, non-blocking background threads/isolates, SQLite WAL & atomic file writes, strict IPC security, and installers for Tauri, Flutter Desktop, Electron, Qt & JavaFX. |

---

## Quick Install on Any Computer (All Projects / Global)

### Windows (PowerShell)
```powershell
git clone https://github.com/Rakhmatovdev/antigravity-skills.git "$HOME\.gemini\config\plugins\fullstack-engineering"
```
*(Or one-liner installer/updater)*:
```powershell
irm https://raw.githubusercontent.com/Rakhmatovdev/antigravity-skills/main/install.ps1 | iex
```

### Linux & macOS (Bash / Zsh)
```bash
git clone https://github.com/Rakhmatovdev/antigravity-skills.git ~/.gemini/config/plugins/fullstack-engineering
```
*(Or one-liner installer/updater)*:
```bash
curl -fsSL https://raw.githubusercontent.com/Rakhmatovdev/antigravity-skills/main/install.sh | bash
```

---

## Single-Project Install (`.agents/`)

To attach these rules and skills to a specific Git repository instead of globally:
```bash
git clone https://github.com/Rakhmatovdev/antigravity-skills.git .agents
```

## Updating on Any Machine

```bash
git -C ~/.gemini/config/plugins/fullstack-engineering pull
```
