---
name: backend-api-architecture
description: >-
  Design, implement, and harden backend services, REST/GraphQL/WebSocket APIs,
  databases, authentication, and background jobs across Node.js, Python, Java,
  and Rust. Activate when building endpoints, data models, auth flows, caching,
  queues, or fixing backend performance and reliability issues.
---

# Backend & API Architecture Workflow

Use this workflow to build secure, maintainable, high-throughput backend systems.

## 1. Layered Separation of Concerns

Keep responsibilities cleanly isolated:
1. **Transport / Handler Layer** (Controllers / Routes): HTTP parsing, auth guard checks, request validation, status codes, and response serialization only. Zero raw SQL or business branching here.
2. **Application / Domain Service Layer**: Pure business rules, transaction orchestration, idempotency, and domain error types.
3. **Repository / Infrastructure Layer**: Database queries, external HTTP clients, caches, and message brokers behind clean interfaces/traits.

## 2. API Contract & Data Integrity Checklist

- **Strict Input Validation:** Validate body, query params, path params, headers, and environment variables at startup/entry (Zod/TypeBox in Node.js, Pydantic v2 in Python, Jakarta Validation in Java, `serde` + typed newtypes in Rust).
- **Consistent Error Envelope:** Map domain errors to accurate HTTP status codes (`400`, `401`, `403`, `404`, `409`, `422`, `429`, `500`) with a predictable JSON structure (`code`, `message`, `details`, `requestId`) — never leak stack traces or SQL errors to clients.
- **Pagination & Filtering:** Default all list endpoints to bounded pagination (`limit` capped, cursor or offset+total) to prevent unbounded memory blowups.
- **Database Discipline:**
  - Always use parameterized queries / prepared statements.
  - Wrap multi-step writes in atomic transactions.
  - Eliminate N+1 queries (use joins, batch loaders, or `WHERE id IN (...)`).
  - Index foreign keys and frequent filter/sort columns.

## 3. Concurrency, Resilience & Security

- **Timeouts & Cancellation:** Every outbound HTTP, RPC, Redis, or DB call must have an explicit timeout (`AbortSignal.timeout`, `httpx.Timeout`, Java `Duration`, Rust `tokio::time::timeout`) and propagate cancellation.
- **Auth & Authorization:** Verify both authentication (token signature, expiry, audience) and object-level authorization (BOLA/IDOR check: does the caller own/have permission for this resource ID?).
- **Secrets & Config:** Fail fast at boot if required environment variables are missing; never log tokens, passwords, PII, or API keys.

## 4. Verification

1. Test happy-path, validation failure (`400`/`422`), unauthorized (`401`/`403`), not-found (`404`), and edge/concurrency cases.
2. Run typecheck, linter, and automated test suite before completing the task.

## References

- [api-error-envelope.md](references/api-error-envelope.md) — canonical JSON error envelope and HTTP status mapping with Node.js/Zod, Python/FastAPI, Java/Spring `ProblemDetail`, and Rust/Axum examples.
