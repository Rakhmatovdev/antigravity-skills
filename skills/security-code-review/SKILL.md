---
name: security-code-review
description: >-
  Perform security reviews and hardening of application code, APIs,
  infrastructure configs, and dependencies — OWASP Top 10, authentication and
  authorization, injection, secrets, supply chain, and secure headers — across
  JS/TS, Node.js, Python, Java, Dart/Flutter, and Rust. Activate when reviewing
  code for vulnerabilities, before releases, when handling auth, payments, file
  uploads, or user input, or when asked to audit security.
---

# Security Code Review & Hardening Workflow

## 1. Scope and Threat Model (5 minutes, always)

Identify the assets (user data, money, credentials), entry points (HTTP routes, webhooks, file uploads, IPC, CLI args), trust boundaries, and the realistic attacker (anonymous user, authenticated tenant, insider).

## 2. High-Signal Checklist

- **Access control:** authorization checked on every object access (IDOR/BOLA), deny by default, server-side role checks, allowlisted fields on create/update (no mass assignment).
- **Injection:** parameterized SQL/ORM only; run processes with argument arrays (never shell string concatenation); NoSQL operator injection; path traversal (resolve the path, then verify it stays inside the allowed base directory).
- **SSRF:** allowlist outbound hosts; block private, loopback, link-local, and cloud metadata ranges (`169.254.169.254`); re-validate after DNS resolution and redirects.
- **XSS:** rely on framework escaping; avoid `innerHTML`, `dangerouslySetInnerHTML`, `v-html` unless sanitized (DOMPurify); set a Content-Security-Policy.
- **Authentication & sessions:** argon2id or bcrypt for passwords; rate limiting and lockout on login/OTP; cookies with `HttpOnly`, `Secure`, `SameSite`; CSRF protection for cookie auth; JWT verification of `alg`, `exp`, `aud`, `iss`, short-lived access tokens, rotated refresh tokens.
- **Secrets & crypto:** no secrets in code, logs, client bundles, or mobile binaries; vetted crypto libraries and CSPRNG only; TLS certificate verification never disabled.
- **File uploads:** size limits, content-type validation by magic bytes, random storage names, storage outside the web root, malware scanning where required.
- **Unsafe deserialization:** never `pickle`, unsafe `yaml.load`, or Java native deserialization on untrusted input.
- **Errors & logging:** generic error messages to clients (no stack traces/SQL); log security events (login failures, permission denials) without passwords, tokens, or PII.
- **Mobile & desktop:** platform secure storage (Keychain/Keystore, `flutter_secure_storage`); Electron `contextIsolation` + `sandbox`, Tauri scoped capabilities; validate every IPC payload.

## 3. Automated Scans (run those available in the project)

| Area | Command |
| :--- | :--- |
| Node.js | `npm audit --omit=dev` |
| Python | `pip-audit`, `bandit -r .` |
| Java | OWASP Dependency-Check (Maven/Gradle plugin) |
| Rust | `cargo audit`, `cargo deny check` |
| Dart / Flutter | `dart pub outdated` (review advisories) |
| Secrets | `gitleaks detect --redact` |
| Containers & IaC | `trivy fs .`, `trivy image <image>` |
| Static analysis | `semgrep scan --config auto` |

## 4. Report Format

List findings in a table: **Severity** (Critical / High / Medium / Low), **Location** (`file:line`), **Impact**, **Exploit scenario**, **Fix**. Fix Critical and High issues directly when they are in scope. Never print discovered secrets — redact them and recommend immediate rotation.

## References

- [secure-headers.md](references/secure-headers.md) — HTTP security headers baseline, `__Host-` session cookie flags, and Nginx / Caddy snippets.
