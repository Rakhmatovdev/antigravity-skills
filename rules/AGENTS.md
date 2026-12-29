# Global Software, Systems, Data & UI Engineering Standards

Apply these standards across every project and codebase unless overridden by explicit workspace rules.

## 1. Frontend, Desktop & Flutter UI Quality Bar

- **No unstyled or generic boilerplate UI:** Every Web, Mobile, or Desktop interface must look intentionally crafted with clear visual hierarchy, balanced whitespace, and cohesive color harmony.
- **Design Tokens First:** Centralize surface tiers, subtle borders, semantic state colors, typography scale (`tabular-nums` for numbers/KPIs/tables), spacing (`4px`/`8px` rhythm), and radii via CSS variables / Tailwind tokens or Flutter `ThemeData` & `ColorScheme`.
- **Complete States & Ergonomics:** Implement `hover`, `focus-visible`, `active`, `disabled`, `loading` (skeletons), `empty`, and actionable `error` states. Desktop views must support keyboard shortcuts, resizable window bounds, and zero UI-thread blocking.
- **Responsive & Accessible:** Adapt cleanly across viewports without overflow; enforce semantic landmarks, WCAG AA contrast, and `prefers-reduced-motion`.

## 2. Clean Code & Polyglot Safety (`JS/TS`, `Node.js`, `Python`, `Java`, `Dart/Flutter`, `Rust`)

- **Strict Types & Boundary Validation:** Validate all external inputs/configs at boundaries (TypeScript strict + Zod, Python type hints + Pydantic, Java `record`/sealed + Bean Validation, Dart 3 sound null-safety + sealed states, Rust `Result<T, E>` with `thiserror`/`anyhow` and zero bare `.unwrap()` on runtime inputs).
- **Security & Resilience:** Never hardcode secrets; always use parameterized queries, explicit timeouts/cancellation on I/O, least-privilege permissions, and structured error handling.

## 3. Domain Excellence (`DevOps & OS`, `BI & Analytics`, `Game Dev`, `Desktop`)

- **DevOps & OS:** Write reproducible, idempotent scripts (`set -euo pipefail` / `$ErrorActionPreference = 'Stop'`), minimal rootless multi-stage containers, healthchecks, graceful `SIGTERM` shutdown, and structured logs/metrics.
- **BI & Data Analytics:** Define explicit data grain before aggregating; verify row counts, null rates, and primary-key uniqueness; use honest, high-signal charts with clear units, period deltas, and zero distorted axes.
- **Game Development:** Use fixed-timestep physics / `dt`-independent movement, object pooling (zero per-frame GC spikes in hot loops), spatial partitioning for collisions, and responsive input feedback.
- **Desktop Development:** Offload heavy file/CPU/DB work off the main UI thread (Rust Tauri commands, Dart `Isolate`, worker threads), use SQLite WAL / atomic file writes, and lock down IPC capabilities.

- **Testing & Security:** Write a failing regression test before fixing bugs and keep tests deterministic (no sleeps or shared state). Review auth/object ownership (IDOR/BOLA), injection, SSRF, XSS, and untrusted uploads before shipping; never weaken security flags to silence errors.

## 4. Mandatory Verification Before Completion

Always run the project's available verification checks (typecheck, linter, build, SQL/data sanity check, or automated tests — `tsc`/`npm test`, `ruff`/`pytest`, `mvn`/`gradle test`, `flutter analyze`/`flutter test`, `cargo clippy`/`cargo test`, `docker build`/`compose config`) and fix all errors you introduced.
