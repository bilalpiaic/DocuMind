# DocuMind Architecture

## Current state (Milestone 1)

```text
┌───────────────────────┐   HTTP (fetch, CORS)   ┌──────────────────────────┐
│ Browser               │ ─────────────────────▶ │ FastAPI (apps/api)       │
│ Next.js UI (apps/web) │   GET /health          │ http://127.0.0.1:8000    │
│ http://localhost:3000 │ ◀───────────────────── │ {"status":"ok",...}      │
└───────────────────────┘                        └──────────────────────────┘
```

Two independent apps in one repository:

- **`apps/web`** – Next.js App Router, TypeScript, Tailwind. A client-side dashboard calls `${NEXT_PUBLIC_API_BASE_URL}/health` (5 s timeout, 30 s polling, manual retry) and renders *connected / checking / disconnected*. Assistant cards and upload buttons are disabled placeholders.
- **`apps/api`** – FastAPI app factory (`app/main.py`), settings in `app/core/config.py` (pydantic-settings), routers under `app/api/routes/`. The only endpoint is `GET /health` → `{"status":"ok","service":"documind-api"}`. CORS allows only the origins in `CORS_ORIGINS` (default `http://localhost:3000`, `http://127.0.0.1:3000`) and only `GET`.

There is no database, auth, file handling, or AI code. Nothing in this milestone talks to Ollama.

### Conventions for growth

- New features are new router modules in `app/api/routes/` registered in `create_app()`.
- Configuration comes from environment variables via `Settings`; no hard-coded hosts.
- The frontend only knows the API through `lib/config.ts` and small client modules in `lib/`.

## Future: remote Ollama (not implemented)

AI inference will run on a **remote Ollama server**. Developer laptops (target: 8 GB RAM, Intel i3) never host models.

```text
Browser ──▶ Next.js ──▶ FastAPI ──(server-side HTTP)──▶ Remote Ollama
                          ▲ only component that knows the Ollama URL
```

Planned design rules:

1. **Backend-only access.** Only FastAPI calls Ollama. The browser never receives the Ollama URL and never contacts Ollama directly, so Ollama's port is not exposed to the public internet through the client and CORS is not needed for it.
2. **Configurable base URL.** A server-side env var (e.g. `OLLAMA_BASE_URL`) in `apps/api/.env`. It must not use the `NEXT_PUBLIC_` prefix. The default stays unset so the API runs without Ollama.
3. **Dedicated client module.** A small service (e.g. `app/services/ollama.py`) wraps an async HTTP client; routes depend on it via FastAPI dependency injection so tests can substitute a fake.
4. **Timeouts and limits.** Explicit connect and read timeouts, bounded request sizes, and a concurrency cap so a slow remote model cannot exhaust the API. Timeouts surface as clear 504/503 errors to the UI.
5. **Streaming.** Long answers are streamed from Ollama through FastAPI to the browser (e.g. Server-Sent Events), keeping the model host hidden.
6. **Secured transport.** The remote host should be reached over HTTPS or a private network/VPN, with an auth token or reverse-proxy authentication held server-side only. Secrets live in env vars, never in the repository or the frontend bundle.
7. **Health and degradation.** A future readiness check can report Ollama reachability separately from `/health` (which stays a cheap liveness probe), so the UI can show "backend up, model unavailable".
8. **Model selection.** Model names (text, and a vision-capable model for screenshots) are server-side configuration, not user input, to prevent arbitrary model use.

Feature sketches (also not implemented): the Document Assistant would add upload, parsing, chunking, embeddings, retrieval, and page-cited answers; the Screenshot Assistant would add image upload, OCR, and vision-model follow-ups. Each requires its own milestone, along with storage and auth decisions.
