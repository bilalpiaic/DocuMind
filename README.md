# DocuMind

**An AI-powered document and screenshot assistant.** Next.js frontend, FastAPI backend.

> **Status: Milestone 1, project foundation.** The Document Assistant and Screenshot Assistant are **placeholders**. There is **no AI, no file upload, no authentication, and no database yet**.

![DocuMind dashboard (desktop)](docs/images/dashboard-desktop.png)

## Overview

DocuMind is being built as an assistant that answers questions about your documents and screenshots. This repository currently contains only the foundation: a responsive Next.js dashboard and a FastAPI backend that talk to each other over HTTP. The dashboard calls `GET /health` and shows whether the backend is connected, checking, or disconnected.

Everything else on the dashboard (the assistants, the upload buttons, Settings) is a disabled "coming soon" placeholder. Nothing in this milestone calls an AI model.

<details>
<summary>Mobile layout</summary>

<img src="docs/images/dashboard-mobile.png" alt="DocuMind dashboard (mobile)" width="300">

</details>

## Features

**Working now (Milestone 1)**

- Responsive dashboard shell with sidebar navigation
- Live backend status badge and system status card: connected, checking, or disconnected, with a 5 s timeout, 30 s polling, and a manual retry button
- FastAPI `GET /health` liveness endpoint, with CORS limited to configured origins
- Windows PowerShell scripts for setup, running both apps, and running all checks

**Planned (not implemented)**

- **Document Assistant**: upload documents, ask questions, get summaries with page citations
- **Screenshot Assistant**: upload screenshots, OCR, visual understanding, follow-up questions
- **Remote Ollama inference**: AI models run on a remote Ollama server that only the backend contacts; developer machines never host models

## Tech stack

| Layer    | Technology |
| -------- | ---------- |
| Frontend | Next.js 16 (App Router), React 19, TypeScript, Tailwind CSS 4 |
| Backend  | Python, FastAPI, Uvicorn, Pydantic / pydantic-settings |
| Tests    | Pytest (backend); ESLint and a production build (frontend) |
| Tooling  | PowerShell scripts in `scripts/` |

## Architecture

The two apps are independent and communicate only over HTTP.

```mermaid
flowchart LR
    Browser["Browser<br/>Next.js UI (apps/web)<br/>http://localhost:3000"] -- "GET /health (fetch, CORS)" --> API["FastAPI (apps/api)<br/>http://127.0.0.1:8000"]
    API -- "200 OK: status ok" --> Browser
    API -. "planned: server-side HTTP" .-> Ollama[("Remote Ollama<br/>not implemented")]
```

The dotted arrow is a design goal, not code: only FastAPI will ever talk to Ollama, and the browser will never see the Ollama URL. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for the current design and the planned Ollama integration rules.

## Folder structure

```text
DocuMind/
├── apps/
│   ├── web/                  # Next.js frontend
│   │   ├── app/              # App Router (layout, page, global CSS)
│   │   ├── components/       # Dashboard, Sidebar, FeatureCard, status components
│   │   ├── hooks/            # useBackendHealth
│   │   ├── lib/              # config + /health client
│   │   └── .env.example
│   └── api/                  # FastAPI backend
│       ├── app/
│       │   ├── main.py       # app factory, CORS, router registration
│       │   ├── core/config.py
│       │   └── api/routes/health.py
│       ├── tests/test_health.py
│       ├── requirements.txt
│       └── .env.example
├── scripts/                  # Windows PowerShell helpers
│   ├── setup.ps1             # one-time setup
│   ├── start-api.ps1         # start FastAPI (no venv activation needed)
│   ├── start-web.ps1         # start Next.js dev server
│   └── check.ps1             # pytest + lint + build
├── docs/
│   ├── ARCHITECTURE.md
│   └── images/               # README screenshots
├── .gitattributes            # LF for source, CRLF for .ps1
├── .gitignore
├── START-HERE.md             # step-by-step guide for non-developers (Windows)
└── README.md
```

## Prerequisites

| Tool | Required version | Notes |
| ---- | ---------------- | ----- |
| Node.js | **20.9 or newer** (20 LTS and 22 LTS) | Next.js 16 does not run on Node 18. Get the LTS from <https://nodejs.org>. |
| Python | **3.10 - 3.14** (3.12 / 3.13 recommended) | python.org installer: tick "Add python.exe to PATH" and keep the "py launcher". |
| Git | any recent version | Optional for running the app. |

New to this? [START-HERE.md](START-HERE.md) walks through the Windows setup step by step.

## Quick start (Windows PowerShell)

Open PowerShell in the project folder (the one containing `README.md`). Keep the project on a short local path such as `C:\dev\DocuMind`, not inside OneDrive or a very long folder path.

**1. One-time setup** (checks Node/Python/Git, creates `apps\api\.venv`, installs everything, creates the env files):

```powershell
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1
```

**2. Start the backend** (PowerShell window 1):

```powershell
powershell -ExecutionPolicy Bypass -File scripts\start-api.ps1
```

**3. Start the frontend** (PowerShell window 2):

```powershell
powershell -ExecutionPolicy Bypass -File scripts\start-web.ps1
```

**4. Open** <http://localhost:3000>. The top-right badge should say **Backend connected**.

`-ExecutionPolicy Bypass` applies to that one command only and changes nothing on your machine. The scripts call `.venv\Scripts\python.exe` directly, so you never need to activate the virtual environment. If you downloaded the project as a zip and see "not digitally signed", either keep using the commands above or run `Get-ChildItem -Recurse scripts | Unblock-File` once.

Script options: `start-api.ps1 -Port 8001 -NoReload` (also `-BindHost`), `start-web.ps1 -Port 3001` (also `-BindHost`). Stop either server with Ctrl+C. Next time you only need steps 2 and 3. If something goes wrong, see [Troubleshooting](#troubleshooting).

## Quick start (macOS / Linux)

The `scripts/*.ps1` helpers are written for Windows PowerShell (they also run under PowerShell 7). Without PowerShell, run the same steps by hand. On Debian/Ubuntu you may first need `sudo apt install python3-venv`.

```bash
# Backend (terminal 1)
cd apps/api
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
cp .env.example .env                      # optional; defaults work locally
.venv/bin/python -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8000

# Frontend (terminal 2)
cd apps/web
npm install
cp .env.example .env.local                # optional; defaults work locally
npm run dev -- -H 127.0.0.1
```

Then open <http://localhost:3000>.

## Manual setup (Windows PowerShell, without the scripts)

```powershell
# Backend
cd apps\api
py -3 -m venv .venv                       # or: python -m venv .venv
.\.venv\Scripts\python.exe -m pip install --upgrade pip
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
Copy-Item .env.example .env               # optional; defaults work locally
.\.venv\Scripts\python.exe -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8000

# Frontend (second PowerShell window)
cd <project folder>\apps\web
npm install
Copy-Item .env.example .env.local         # optional; defaults work locally
npm run dev -- -H 127.0.0.1
```

Using `.\.venv\Scripts\python.exe -m ...` avoids activation. If you prefer activation, run `.\.venv\Scripts\Activate.ps1` (see Troubleshooting if it is blocked), then `pytest` and `uvicorn ...` work without the prefix.

## URLs

| Service | URL |
| ------- | --- |
| Frontend | <http://localhost:3000> |
| Backend health | <http://127.0.0.1:8000/health> |
| API docs (Swagger) | <http://127.0.0.1:8000/docs> |

`/health` returns `{"status":"ok","service":"documind-api"}`. The dashboard shows **Backend connected** when it answers, and **Backend disconnected** (with a retry button) when the API is stopped, unreachable, or times out (5 s). It re-checks every 30 s.

## Environment variables

Only `.env.example` files are committed; real `.env` files are git-ignored. Both apps run with the defaults, so copying the files is optional.

| File | Variable | Default | Purpose |
| ---- | -------- | ------- | ------- |
| `apps/api/.env` | `CORS_ORIGINS` | `http://localhost:3000,http://127.0.0.1:3000` | Comma-separated browser origins allowed to call the API |
| `apps/web/.env.local` | `NEXT_PUBLIC_API_BASE_URL` | `http://127.0.0.1:8000` | Where the browser finds the FastAPI backend |

`NEXT_PUBLIC_*` values are embedded at build/dev-server start, so restart `npm run dev` after changing them. Never put secrets in `NEXT_PUBLIC_*` variables.

## Tests and checks

**All at once (Windows PowerShell, after setup):**

```powershell
powershell -ExecutionPolicy Bypass -File scripts\check.ps1
```

**Individually:**

```bash
# Backend (from apps/api; on Windows use .\.venv\Scripts\python.exe)
.venv/bin/python -m pytest

# Frontend (from apps/web)
npm run lint
npm run build
```

Other frontend scripts: `npm run dev` (development server) and `npm start` (serve a production build after `npm run build`).

## Project status and roadmap

| Milestone | Scope | Status |
| --------- | ----- | ------ |
| **1. Foundation** | Next.js dashboard, FastAPI `/health`, live connection status, setup/start/check scripts, architecture doc | **Done** |
| Later milestones | Not yet scoped or scheduled. Candidates, in no fixed order: file upload and storage, document parsing and retrieval with page citations, screenshot OCR and vision, remote Ollama integration, authentication, a database | Planned |

Explicitly out of scope for Milestone 1: auth, accounts, database, file uploads, document parsing, embeddings/RAG, Ollama integration, OCR, vision models, billing, deployment.

## Troubleshooting

**"running scripts is disabled on this system" / execution policy**
Use the `powershell -ExecutionPolicy Bypass -File ...` commands above. They need no policy change. To allow scripts permanently for your user only: `Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned`. You can also skip `Activate.ps1` completely by calling `.venv\Scripts\python.exe` directly.

**`python` is not recognised, or opens the Microsoft Store**
Install Python from python.org, then open a **new** PowerShell window. Try the launcher instead: `py -3 --version`. If `python` still opens the Store, turn off the "python.exe" and "python3.exe" App execution aliases in Windows Settings > Apps > Advanced app settings > App execution aliases. `setup.ps1` tries `py -3.13`, `py -3.12`, `py -3.11`, `py -3.10`, `py -3`, `python` and `python3` automatically and skips the Store stub.

**Wrong Python version**
Check with `py -0p` (lists installed versions). DocuMind supports 3.10 - 3.14. Python 3.9 or older fails at `pip install`. Delete `apps\api\.venv` and re-run `scripts\setup.ps1` after installing a supported version.

**Port 8000 or 3000 already in use**
Find the process: `netstat -ano | findstr :8000` (last column is the PID), then stop it in Task Manager or `taskkill /PID <pid> /F`. Or use another port: `start-api.ps1 -Port 8001` and set `NEXT_PUBLIC_API_BASE_URL=http://127.0.0.1:8001` in `apps\web\.env.local` (restart the web server); `start-web.ps1 -Port 3001` and add `http://localhost:3001` to `CORS_ORIGINS` in `apps\api\.env` (restart the API).

**Windows Firewall prompt**
The scripts bind both servers to `127.0.0.1` (this computer only), which normally does not trigger a prompt. If one appears (for example after running `npm run dev` or `uvicorn --host 0.0.0.0` yourself), choose "Cancel"/"Private networks only"; DocuMind does not need inbound network access.

**Dashboard says "Backend disconnected"**
1. Is the API window running and showing "Application startup complete"? Open http://127.0.0.1:8000/health in the browser; it should show `{"status":"ok","service":"documind-api"}`.
2. `localhost` vs `127.0.0.1` (CORS): the browser's origin must be listed in `CORS_ORIGINS`. The defaults allow both `http://localhost:3000` and `http://127.0.0.1:3000`. If you open the site on another host or port (for example `http://192.168.1.20:3000` or `:3001`), add it to `CORS_ORIGINS` in `apps\api\.env` and restart the API.
3. If you changed the API port or host, update `NEXT_PUBLIC_API_BASE_URL` in `apps\web\.env.local` and restart `start-web.ps1` (the value is read at startup).
4. A VPN, proxy or security tool blocking `127.0.0.1` can also cause this; try pausing it.

**`npm install` fails**
- `EBADENGINE` / "Unsupported engine": your Node.js is older than 20.9. Install the current LTS, open a new PowerShell window, check with `node --version`.
- `EPERM`, `EBUSY`, or "locked file": close editors and stop antivirus/OneDrive sync on the folder, delete `apps\web\node_modules`, run again. Prefer a path outside OneDrive.
- Network, proxy or certificate errors (`ETIMEDOUT`, `ECONNRESET`, `SELF_SIGNED_CERT_IN_CHAIN`): check the connection; behind a corporate proxy run `npm config set proxy http://host:port` and `npm config set https-proxy http://host:port`.
- Run `npm cache verify`, delete `node_modules` and retry. A clean install uses the committed `package-lock.json`.

**Node too old / `node` not found**
Install the LTS release from <https://nodejs.org> (or `winget install OpenJS.NodeJS.LTS`), then open a **new** PowerShell window so PATH refreshes.

**`pip install` fails**
Upgrade pip (`.\.venv\Scripts\python.exe -m pip install --upgrade pip`), check proxy/network, and make sure you use 64-bit Python 3.10 - 3.14. All backend packages ship pre-built Windows wheels, so no C compiler is needed.

**`.env` changes are ignored**
Save the file as UTF-8 (a BOM is accepted) with the name exactly `.env` (not `.env.txt`; enable "File name extensions" in Explorer). Avoid creating it with `echo ... > .env` in Windows PowerShell 5.1, which writes UTF-16; use `Copy-Item .env.example .env` and edit it in an editor.
