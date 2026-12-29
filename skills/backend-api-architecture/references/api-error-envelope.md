# Consistent API Error Envelope

Use one predictable error shape across every endpoint and stack so clients can handle errors reliably without parsing prose. Never expose stack traces, SQL errors, or internal hostnames to callers.

## Canonical JSON Contract

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Request validation failed.",
    "details": [{ "field": "email", "issue": "invalid email address" }],
    "requestId": "req_01JXYZ..."
  }
}
```

| HTTP Status | `code` example | When to use |
| :--- | :--- | :--- |
| `400` | `BAD_REQUEST` | Malformed JSON or syntactically invalid input |
| `401` | `UNAUTHENTICATED` | Missing, expired, or invalid auth credential |
| `403` | `FORBIDDEN` | Authenticated, but lacks permission for this resource (IDOR/BOLA) |
| `404` | `NOT_FOUND` | Resource does not exist (or hidden to avoid leaking existence) |
| `409` | `CONFLICT` | Duplicate unique key or stale optimistic lock version |
| `422` | `VALIDATION_ERROR` | Well-formed payload violating domain/schema rules |
| `429` | `RATE_LIMITED` | Too many requests (include `Retry-After` header) |
| `500` | `INTERNAL_ERROR` | Unexpected failure (log full details server-side with `requestId`) |

## Node.js / TypeScript (Zod + Express/Fastify pattern)

```ts
import { z } from "zod";

export class AppError extends Error {
  constructor(
    public readonly status: number,
    public readonly code: string,
    message: string,
    public readonly details?: unknown,
  ) {
    super(message);
  }
}

export function formatZodIssues(err: z.ZodError) {
  return err.issues.map((i) => ({
    field: i.path.join(".") || "_root",
    issue: i.message,
  }));
}
```

## Python (FastAPI + Pydantic v2)

```python
from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from pydantic import BaseModel

class AppError(Exception):
    def __init__(self, status: int, code: str, message: str, details=None) -> None:
        self.status, self.code, self.message, self.details = status, code, message, details

def register_error_handlers(app: FastAPI) -> None:
    @app.exception_handler(AppError)
    async def handle_app_error(request: Request, exc: AppError) -> JSONResponse:
        req_id = getattr(request.state, "request_id", None)
        return JSONResponse(
            status_code=exc.status,
            content={"error": {"code": exc.code, "message": exc.message, "details": exc.details, "requestId": req_id}},
        )
```

## Java (Spring Boot 3 RFC 9457 `ProblemDetail`)

```java
@RestControllerAdvice
public class GlobalExceptionHandler {
    @ExceptionHandler(DomainException.class)
    ProblemDetail handleDomain(DomainException ex, HttpServletRequest req) {
        ProblemDetail pd = ProblemDetail.forStatusAndDetail(ex.status(), ex.getMessage());
        pd.setProperty("code", ex.code());
        pd.setProperty("requestId", req.getHeader("X-Request-Id"));
        return pd;
    }
}
```

## Rust (Axum `IntoResponse` + `thiserror`)

```rust
use axum::{http::StatusCode, response::{IntoResponse, Response}, Json};
use serde::Serialize;

#[derive(Serialize)]
struct ErrorBody<'a> { code: &'a str, message: &'a str }

#[derive(thiserror::Error, Debug)]
pub enum ApiError {
    #[error("resource not found")]
    NotFound,
    #[error("conflict: {0}")]
    Conflict(String),
    #[error(transparent)]
    Internal(#[from] anyhow::Error),
}

impl IntoResponse for ApiError {
    fn into_response(self) -> Response {
        let (status, code, msg) = match &self {
            Self::NotFound => (StatusCode::NOT_FOUND, "NOT_FOUND", "Resource not found."),
            Self::Conflict(m) => (StatusCode::CONFLICT, "CONFLICT", m.as_str()),
            Self::Internal(err) => {
                tracing::error!(error = ?err, "unhandled internal error");
                (StatusCode::INTERNAL_SERVER_ERROR, "INTERNAL_ERROR", "Internal server error.")
            }
        };
        (status, Json(serde_json::json!({ "error": ErrorBody { code, message: msg } }))).into_response()
    }
}
```
