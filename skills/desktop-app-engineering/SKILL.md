---
name: desktop-app-engineering
description: >-
  Architect, build, and package responsive native and cross-platform desktop
  applications using Tauri (Rust + Web), Flutter Desktop, Electron, Python
  (PySide6/Qt), or JavaFX. Activate whenever building desktop apps, native OS
  integrations, system tray/menus, local SQLite storage, IPC, or installers.
---

# Desktop Application Engineering Workflow

## 1. Native Desktop UX & Window Ergonomics

A desktop app must feel like a first-class OS citizen, not a cramped mobile page in a window:
- **Window Management:** Set sensible default and `minWidth`/`minHeight` bounds, persist & restore window size/position across launches (clamped to currently connected monitors!), and handle DPI / multi-monitor scaling cleanly.
- **Keyboard-First Productivity:** Wire standard OS shortcuts (`Ctrl/Cmd+K` command palette, `Ctrl/Cmd+S`, `Ctrl/Cmd+F`, `Ctrl/Cmd+,` settings, `Esc` dismiss, arrow-key list navigation) and full focus rings.
- **Desktop Patterns:** Multi-pane resizable split views, virtualized data tables/trees for 10,000+ items, native context menus (right-click), drag-and-drop file import, system tray integration (where appropriate), and native file open/save dialogs.

## 2. Non-Blocking Concurrency & Local Data Persistence

- **Never Freeze the UI Thread:** Keep main/render thread work under `16ms`. Offload file scanning, compression, encryption, large JSON/CSV parsing, SQLite queries, and network sync to:
  - **Tauri / Rust:** Async `#[tauri::command]` handlers & `tokio::task::spawn_blocking` with progress events streamed back to the UI.
  - **Flutter Desktop:** `Isolate.run` / background isolates + `Stream` progress updates.
  - **Electron:** UtilityProcess / Worker Threads (never block the main Electron process!).
  - **Python Qt / JavaFX:** `QThreadPool`/`QRunnable` or Java `Task`/Virtual Threads, marshaling UI updates back to the UI thread safely.
- **Crash-Safe Local Storage:**
  - Store user data, config, logs, and caches in OS-standard directories (`%APPDATA%` / `%LOCALAPPDATA%` on Windows, `~/Library/Application Support` on macOS, XDG dirs on Linux) — never write inside the application install directory.
  - Enable **WAL mode** (`PRAGMA journal_mode=WAL; PRAGMA foreign_keys=ON;`) on local SQLite databases and use schema migrations.
  - Save user documents atomically (write temp file -> `fsync` -> atomic rename) so power loss never corrupts user files.

## 3. IPC Security & Packaging

- **Least-Privilege IPC:** Validate every IPC payload crossing from WebView/UI to native backend; scope filesystem/shell capabilities strictly (in Tauri v2 use scoped capabilities/ACL; in Electron enforce `contextIsolation: true`, `nodeIntegration: false`, `sandbox: true`, and a narrow `contextBridge` API).
- **Release Readiness:** Configure app icons, version metadata, structured local rotating log files for field debugging, graceful single-instance locking (when needed), and reproducible installer builds (`.msi`/NSIS, `.dmg`, `.AppImage`/`.deb`).

## References

- [sqlite-wal-and-ipc.md](references/sqlite-wal-and-ipc.md) — SQLite WAL pragmas, crash-safe atomic write in Rust, secure Electron `contextBridge`, and least-privilege Tauri v2 capability JSON.
