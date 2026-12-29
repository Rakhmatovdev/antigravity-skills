# Crash-Safe Local Storage & Secure IPC Templates

## 1. SQLite Pragmas (Enable Immediately on Connection Open)

```sql
PRAGMA journal_mode = WAL;          -- Concurrent reads + crash resilience
PRAGMA synchronous = NORMAL;        -- Safe with WAL, fast desktop writes
PRAGMA foreign_keys = ON;           -- Disabled by default in SQLite!
PRAGMA busy_timeout = 5000;         -- Wait 5s instead of failing with SQLITE_BUSY
PRAGMA temp_store = MEMORY;
```

Always store database files in the OS user data directory (`%LOCALAPPDATA%` / `%APPDATA%` on Windows, `~/Library/Application Support` on macOS, `$XDG_DATA_HOME` on Linux) — never next to the executable.

## 2. Atomic File Write (Rust)

Prevents half-written/corrupted user files on power loss or crash:

```rust
use std::{fs::{self, File}, io::{self, Write}, path::Path};

pub fn write_atomic(target: &Path, bytes: &[u8]) -> io::Result<()> {
    let dir = target.parent().ok_or_else(|| io::Error::new(io::ErrorKind::InvalidInput, "missing parent dir"))?;
    let tmp = dir.join(format!(".{}.tmp", target.file_name().and_then(|n| n.to_str()).unwrap_or("file")));
    {
        let mut f = File::create(&tmp)?;
        f.write_all(bytes)?;
        f.sync_all()?;
    }
    fs::rename(&tmp, target)?;
    Ok(())
}
```

*(Note: on Windows, `fs::rename` replaces an existing file on modern Rust/Win10+ when in the same directory; for cross-volume moves, copy + sync + rename.)*

## 3. Electron Secure Window & `contextBridge`

```ts
// main.ts — NEVER weaken these defaults for untrusted or remote content.
const win = new BrowserWindow({
  width: 1200,
  height: 800,
  minWidth: 720,
  minHeight: 480,
  webPreferences: {
    contextIsolation: true,
    nodeIntegration: false,
    sandbox: true,
    preload: path.join(__dirname, "preload.js"),
  },
});

// preload.ts — expose narrow typed commands, never raw ipcRenderer!
import { contextBridge, ipcRenderer } from "electron";

contextBridge.exposeInMainWorld("desktopApi", {
  readNote: (id: string): Promise<string> => ipcRenderer.invoke("notes:read", id),
  saveNote: (id: string, body: string): Promise<void> => ipcRenderer.invoke("notes:save", { id, body }),
});
```

Validate every argument inside `ipcMain.handle(...)` with Zod (and verify resolved paths stay inside the allowed workspace directory).

## 4. Tauri v2 Scoped Capability (`src-tauri/capabilities/default.json`)

Grant only the exact commands and directories a window needs:

```json
{
  "$schema": "../gen/schemas/desktop-schema.json",
  "identifier": "default",
  "description": "Least-privilege capability for the main window.",
  "windows": ["main"],
  "permissions": [
    "core:default",
    "dialog:allow-open",
    "dialog:allow-save",
    {
      "identifier": "fs:allow-read-text-file",
      "allow": [{ "path": "$APPDATA/**" }]
    }
  ]
}
```
