# HTTP Security Headers & Cookie Hardening

Apply these headers at the reverse proxy (Nginx/Caddy) or application middleware. Tighten `Content-Security-Policy` to the exact origins your app loads.

## Baseline Headers

| Header | Recommended value |
| :--- | :--- |
| `Strict-Transport-Security` | `max-age=31536000; includeSubDomains` *(add `; preload` only when every subdomain supports HTTPS permanently)* |
| `X-Content-Type-Options` | `nosniff` |
| `Referrer-Policy` | `strict-origin-when-cross-origin` |
| `X-Frame-Options` | `DENY` *(or `frame-ancestors 'none'` in CSP)* |
| `Permissions-Policy` | `camera=(), microphone=(), geolocation=(), payment=()` |
| `Content-Security-Policy` | `default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data: https:; connect-src 'self'; frame-ancestors 'none'; base-uri 'self'; form-action 'self'` |

## Session Cookie Flags

```text
Set-Cookie: __Host-session=<opaque-random-id>; Path=/; Secure; HttpOnly; SameSite=Lax; Max-Age=86400
```

- `__Host-` prefix forces `Secure`, `Path=/`, and no `Domain` attribute (prevents subdomain cookie injection).
- Pair cookie auth with CSRF protection on state-changing requests (`Origin`/`Sec-Fetch-Site` checks and/or anti-CSRF token).

## Nginx

```nginx
add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
add_header X-Content-Type-Options "nosniff" always;
add_header Referrer-Policy "strict-origin-when-cross-origin" always;
add_header X-Frame-Options "DENY" always;
add_header Permissions-Policy "camera=(), microphone=(), geolocation=(), payment=()" always;
add_header Content-Security-Policy "default-src 'self'; frame-ancestors 'none'; base-uri 'self'; form-action 'self'" always;
server_tokens off;
```

## Caddy

```caddyfile
header {
    Strict-Transport-Security "max-age=31536000; includeSubDomains"
    X-Content-Type-Options "nosniff"
    Referrer-Policy "strict-origin-when-cross-origin"
    X-Frame-Options "DENY"
    Permissions-Policy "camera=(), microphone=(), geolocation=(), payment=()"
    Content-Security-Policy "default-src 'self'; frame-ancestors 'none'; base-uri 'self'; form-action 'self'"
    -Server
}
```
