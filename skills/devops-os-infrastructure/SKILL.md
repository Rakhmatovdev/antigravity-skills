---
name: devops-os-infrastructure
description: >-
  Architect, automate, and troubleshoot DevOps pipelines, Docker/Kubernetes
  containers, CI/CD (GitHub Actions, GitLab CI), Linux/Windows OS internals,
  shell/PowerShell automation, networking, reverse proxies, and observability.
  Activate on infrastructure, deployment, server, container, or OS tasks.
---

# DevOps, Infrastructure & OS Engineering Workflow

## 1. OS & Systems Scripting Discipline (Linux & Windows)

- **Fail-Fast & Idempotent Scripts:**
  - **Bash / POSIX:** Start with `set -euo pipefail`, quote variable expansions (`"$var"`), use `trap` for temp cleanup, and make operations idempotent (safe to re-run).
  - **PowerShell:** Set `$ErrorActionPreference = 'Stop'`, use typed `param(...)` blocks, `Join-Path`, and structured objects instead of brittle text parsing.
- **Process, Memory & GPU Diagnostics:** Inspect real resource bottlenecks before tuning — check CPU load vs I/O wait, RSS vs virtual memory, open file descriptors/ports, GPU P-states/VRAM (`nvidia-smi`), and service logs (`journalctl` / Windows Event Log).
- **Atomic File & Service Operations:** Write config updates to a temporary file in the same directory, validate syntax (`nginx -t`, `sshd -t`, `docker compose config`), then atomically rename/reload; handle `SIGTERM`/`SIGINT` for graceful connection draining.

## 2. Containerization & Orchestration (`Docker` / `Kubernetes`)

- **Hardened Multi-Stage Dockerfiles:**
  1. Pin specific base image tags (`node:24-alpine`, `python:3.12-slim`, `rust:1.85-bookworm` -> `gcr.io/distroless/cc-debian12`).
  2. Copy lockfiles (`package-lock.json`, `uv.lock`, `Cargo.lock`) before source code to maximize layer cache hits.
  3. Run the runtime container as a **non-root user** (`USER appuser`), add `.dockerignore`, and define a real `HEALTHCHECK`.
- **Docker Compose & Kubernetes:**
  - Use explicit internal bridge networks, `depends_on: { condition: service_healthy }`, named volumes, and resource limits (`cpus`, `memory` / K8s `requests` & `limits`).
  - Configure `readinessProbe` (traffic gating) separately from `livenessProbe` (restart gating) so slow downstream dependencies do not trigger cascading pod restarts.

## 3. CI/CD, Security & Observability

- **CI/CD Pipelines (GitHub Actions / GitLab CI):** Cache dependency directories keyed by lockfile hash; separate fast stages (`lint` + `typecheck` + `unit test`) from build/scan/deploy; require immutable artifact tags (Git SHA) and clear rollback steps.
- **Networking & TLS:** Enforce TLS 1.2+/1.3, security headers (`HSTS`, `CSP`, `X-Content-Type-Options`), rate limiting at edge/reverse-proxy (Nginx/Caddy/Traefik), and firewall least-privilege port exposure.
- **Observability Triad:** Emit structured JSON logs with correlation/trace IDs, RED metrics (Rate, Errors, Duration percentiles `p50/p95/p99`), and actionable alerts tied to SLOs rather than noisy raw CPU spikes.

## References

- [dockerfiles.md](references/dockerfiles.md) — hardened multi-stage, non-root Dockerfiles for Node.js, Python (uv), and Rust, plus `.dockerignore`.
- [github-actions-ci.yml](references/github-actions-ci.yml) — CI jobs for Node.js, Python, Rust, Flutter, and Java with caching and concurrency control.
