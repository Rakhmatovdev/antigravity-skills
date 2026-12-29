---
name: polyglot-lang-idioms
description: >-
  Production idioms, modern language features, performance patterns, and
  verification commands for JavaScript/TypeScript, Node.js, Python, Java,
  Dart/Flutter, and Rust. Activate when writing significant application logic,
  setting up a new project, refactoring, or debugging across these languages.
---

# Polyglot Engineering Idioms (`JS/Node`, `Python`, `Java`, `Dart/Flutter`, `Rust`)

Apply the language-specific engineering rules below for the active stack in the workspace.

## JavaScript / TypeScript & Node.js
- **Modern Runtime:** Prefer native Node.js 20–24+ APIs (`fetch`, `node:test`, `node:fs/promises`, `AbortSignal.timeout`, `crypto.randomUUID()`, `structuredClone`) over redundant dependencies.
- **Type Safety:** Avoid `any`; use discriminated unions, `unknown` + narrowing, `satisfies`, and `readonly` data structures.
- **Async Safety:** Never leave floating promises; handle `Promise.allSettled` for partial failures and stream large files/payloads instead of buffering entire files into memory.
- **Verify:** `npx tsc --noEmit`, `npm run lint`, `npm test`.

## Python
- **Modern Python (3.11+):** Use full type hints (`list[str]`, `X | None`, `TypedDict`, `Protocol`), `pathlib.Path`, `dataclasses(slots=True)` or `pydantic.BaseModel`, and `asyncio.TaskGroup` for structured concurrency.
- **Pitfalls to Avoid:** Never use mutable default arguments (`def fn(items=[])`), bare `except:`, or blocking synchronous I/O (`requests`, `time.sleep`) inside `async def` coroutines.
- **Verify:** `ruff check .`, `mypy .` / `pyright`, `pytest`.

## Java
- **Modern Java (17/21+):** Use `record` for immutable DTOs/value objects, `sealed` hierarchies + pattern-matching `switch`, `var` for obvious local types, and virtual threads (`Executors.newVirtualThreadPerTaskExecutor()`) for high-concurrency I/O when on Java 21+.
- **Safety:** Never use raw generic types, return empty collections instead of `null`, use `Optional<T>` for nullable return values (not fields/params), and close resources with `try-with-resources`.
- **Verify:** `./mvnw test` or `./gradlew check`.

## Dart & Flutter
- **Dart 3+ Idioms:** Use records, pattern matching, `sealed class` for exhaustive UI states (`Loading | Data | Error`), `final`/`const` everywhere possible, and extension types where helpful.
- **Flutter Performance:** Keep `build()` methods pure and fast (zero I/O or heavy allocation inside `build`), split large widgets into small `const` sub-widgets instead of helper methods, dispose every `TextEditingController`/`AnimationController`/`StreamSubscription`, and check `if (!context.mounted) return;` after `await`.
- **Verify:** `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, `flutter test`.

## Rust
- **Idiomatic Ownership & Types:** Encode invariants in the type system (enums, newtypes, `NonZero*`); prefer borrowing (`&str`, `&[T]`) in function arguments over unnecessary `.clone()` or `&String`/`&Vec<T>`.
- **Error Handling & Async:** Use `thiserror` for library/domain errors and `anyhow` at binary boundaries with `.context("...")`; never block the `tokio` executor with CPU-heavy or synchronous `std::fs` work (`tokio::task::spawn_blocking`).
- **Verify:** `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings`, `cargo test`.

## References

- [project-configs.md](references/project-configs.md) — strict starter configs for TypeScript (`tsconfig.json`), Python (`pyproject.toml`), Rust (`Cargo.toml` lints), and Dart/Flutter (`analysis_options.yaml`).
