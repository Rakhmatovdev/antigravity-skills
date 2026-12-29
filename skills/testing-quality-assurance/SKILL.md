---
name: testing-quality-assurance
description: >-
  Design and write reliable automated tests — unit, integration, contract, and
  end-to-end (Playwright) — plus test data, mocking strategy, coverage, and
  flaky-test triage across JS/TS, Node.js, Python, Java, Dart/Flutter, and Rust.
  Activate when adding features, fixing bugs, setting up test infrastructure, or
  when tests are flaky, slow, or missing.
---

# Testing & Quality Assurance Workflow

## 1. Strategy

- **Bug fix = failing regression test first.** Reproduce the bug in a test, watch it fail, then fix.
- **Test behavior, not implementation.** Assert on public outputs, rendered UI, HTTP responses, and persisted state — not private methods or call counts.
- **Pyramid shape:** many fast unit tests, fewer integration tests against real dependencies (DB, queue via containers), a thin layer of E2E tests for critical user journeys (sign-in, checkout, core CRUD).
- **Name tests as specifications:** `returns 409 when email already exists`, not `test2`.

## 2. Determinism (zero flaky tests)

- Inject the clock, seed random generators, and use fake timers — never depend on wall-clock time or real randomness.
- Isolate state per test: transaction rollback, unique schema/DB per worker, or Testcontainers. No test may depend on another test's order or leftovers.
- Never `sleep` to wait — poll for a condition with a timeout (web-first assertions, `waitFor`, `pumpAndSettle` with care).
- Mock only at system boundaries (external HTTP, payment, email, OS). Prefer in-memory fakes over deep mock chains for your own domain.

## 3. Toolchain by Language

| Stack | Runner | Boundary mocking | Coverage / extras |
| :--- | :--- | :--- | :--- |
| JS/TS, Node.js | Vitest or `node:test` | MSW, `nock` | `vitest --coverage` (v8), Playwright for E2E |
| Python | pytest (+ `pytest-xdist`) | `respx` / `pytest-httpx`, `pytest-mock` | `pytest-cov`, Hypothesis property tests |
| Java | JUnit 5 + AssertJ | Mockito, WireMock, Testcontainers | JaCoCo, PIT mutation testing |
| Dart / Flutter | `package:test`, `flutter_test` | `mocktail`, fake repositories | widget + golden tests, `integration_test` |
| Rust | `cargo test` / `cargo nextest` | `wiremock`, trait-based fakes | `cargo llvm-cov`, `proptest`, `insta` snapshots |

## 4. End-to-End (Playwright)

- Use role/label locators (`getByRole`, `getByLabel`) and web-first assertions (`await expect(locator).toBeVisible()`); no fixed timeouts.
- Seed data through the API or DB fixtures, not by clicking through setup UI.
- Record traces/screenshots on retry only; run in CI headless across Chromium (+ WebKit/Firefox for critical flows).

## 5. Coverage & Flaky Triage

- Target meaningful coverage on business-critical branches and error paths; do not chase 100% line coverage.
- Detect flakiness by repeating (`--repeat-each=20`, `pytest --count` / `pytest-randomly`, `cargo nextest --retries 0` in a loop), classify the cause (timing, shared state, order, environment), and fix the root cause. Quarantine only with a tracked ticket.

## 6. Verification

Run the relevant suite, report pass/fail/skip counts, and never mark work complete with failing or newly skipped tests.

## References

- [playwright.config.ts](references/playwright.config.ts) — CI-ready Playwright E2E configuration with retry traces, webServer health check, and desktop/mobile projects.
