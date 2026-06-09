# New Service — Scaffold a New Microservice

Scaffold a new microservice with the correct structure, Dockerfile, CI template, and CLAUDE.md.

The user provides: service name, category, and language.

## Steps

1. **Confirm details:**
   - Service name (e.g. `{{PROJECT}}-invoice-service`)
   - Category: `backend`, `ai`, `frontend`, or `infra`
   - Language: `go`, `python`, or `nodejs`
   - Brief description of what it does (one sentence)

2. **Read an existing similar service** — find one service of the same language in `modules/<category>/`
   and read its `Dockerfile`, `go.mod`/`package.json`/`pyproject.toml`, and README to understand
   established conventions before writing anything.

3. **Create the service directory** at `modules/<category>/<service-name>/` with:

   **Standard files (all languages):**
   - `README.md` — what the service does, how to run it, how to test it
   - `Dockerfile` — multi-stage, multi-arch (see below)
   - `CLAUDE.md` — service context: purpose, API contract, upstream/downstream services

   **Go:**
   - `go.mod` with module path matching the org convention
   - `cmd/<service>/main.go` — entry point
   - `internal/` — private packages
   - ARM64-ready Dockerfile pattern:
     ```dockerfile
     FROM --platform=$BUILDPLATFORM golang:1.23-alpine AS builder
     ARG TARGETOS=linux TARGETARCH=amd64
     WORKDIR /app
     COPY . .
     RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} go build -o /bin/service ./cmd/<service>
     FROM gcr.io/distroless/static-debian12
     COPY --from=builder /bin/service /bin/service
     ENTRYPOINT ["/bin/service"]
     ```

   **Python (uv):**
   ```bash
   uv init --no-readme
   uv python pin 3.12
   uv add fastapi uvicorn pydantic httpx structlog
   uv add --dev pytest pytest-asyncio ruff mypy
   ```
   - `src/<module_name>/` and `tests/` with `__init__.py`
   - `python:3.12-slim` is already multi-arch — standard Dockerfile works for both architectures

   **Node.js:**
   - `package.json`, `tsconfig.json`
   - Non-root user in Dockerfile final stage

4. **Copy the CI template:**
   - Go: copy `.github/templates/ci-go.yml` → `.github/workflows/ci.yml` in the service dir
   - Python: copy `.github/templates/ci-python.yml` → `.github/workflows/ci.yml`
   - Replace every `# REPLACE:` line with the service-specific value (service name, env vars, ports)

5. **Report what was created and what remains manual:**
   - Create the GitHub repo under the org
   - If using submodules: `git submodule add <github-url> modules/<category>/<service-name>`
   - Register route in the API gateway (if applicable)
   - Add GitOps/deployment manifest (use the devops agent for this)
