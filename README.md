# 🎯 AI Resume ATS Scorer

[![Python](https://img.shields.io/badge/Python-3.11-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-Backend-009688?logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com/)
[![Streamlit](https://img.shields.io/badge/Streamlit-Frontend-FF4B4B?logo=streamlit&logoColor=white)](https://streamlit.io/)
[![Supabase](https://img.shields.io/badge/Supabase-Auth%20%26%20DB-3ECF8E?logo=supabase&logoColor=white)](https://supabase.com/)
[![Groq](https://img.shields.io/badge/Groq-Llama%203.3%2070B-F55036)](https://console.groq.com/)
[![Railway](https://img.shields.io/badge/Deployed%20on-Railway-0B0D0E?logo=railway&logoColor=white)](https://railway.app/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](./LICENSE)

An AI-powered **Applicant Tracking System (ATS) Resume Scorer** that evaluates how well a resume passes automated screening and matches a target job description. Built with **FastAPI**, **Streamlit**, **spaCy**, **Sentence Transformers**, **Groq LLM (Llama 3.3 70B)**, and **Supabase** — featuring semantic skill validation, detailed category breakdowns, actionable improvement checklists, history tracking, and downloadable 4-part PDF reports.

---

## 🌐 Live Deployment

| Service | URL |
|---|---|
| **Frontend (Streamlit App)** | [https://frontend-production-5574e53b.up.railway.app](https://frontend-production-5574e53b.up.railway.app) |
| **Backend (FastAPI)** | [https://backend-production-483a36aa.up.railway.app](https://backend-production-483a36aa.up.railway.app) |
| **Interactive API Docs (Swagger)** | [https://backend-production-483a36aa.up.railway.app/docs](https://backend-production-483a36aa.up.railway.app/docs) |
| **Health Check** | [https://backend-production-483a36aa.up.railway.app/api/v1/health](https://backend-production-483a36aa.up.railway.app/api/v1/health) |

---

## ✨ Features

- **Multi-format Resume Parsing** — Extracts structured text and embedded hyperlinks from PDF (`pdfplumber` with `PyPDF2` fallback) and DOCX (`python-docx`) files, validated by MIME type (`python-magic`).
- **LLM-Powered Structured Extraction** — Uses Groq (`llama-3.3-70b-versatile`) with retry logic to parse sections, skills, experience durations, projects, action verbs, and ATS keywords into validated JSON.
- **5-Dimension ATS Scoring** — Scores formatting, keywords & skills, content quality, semantic skill validation, and ATS compatibility on a 0–100 scale with transparent penalties and bonuses.
- **Semantic Skill Validation** — Verifies that listed skills actually appear in project or experience descriptions using exact matching plus `all-MiniLM-L6-v2` cosine similarity embeddings.
- **Job Description (JD) Matching** — Compares resumes against a pasted or uploaded `.txt` job description using fuzzy keyword normalization (`rapidfuzz`) and semantic similarity to surface matched keywords, missing keywords, and skills gaps.
- **Actionable Feedback Engine** — Flags prioritized issues (`High`, `Moderate`, `Low`) with explanations, locations, concrete fix steps, and rewritten example bullets.
- **Downloadable 4-Part PDF Report** — Generates styled HTML reports via Jinja2 and combines them into a single PDF using WeasyPrint (Score Summary, Skill Validation & Content, JD Match Analysis, and Recommendations Checklist).
- **Authentication & Persistent History** — Secured with Supabase Auth (email/password + Google OAuth PKCE) and JWT verification (JWKS for ES256/RS256 and HS256 fallback). Saves past analyses per user in Supabase.

---

## 🏗️ Architecture

```mermaid
flowchart LR
    U[User Browser] -->|HTTPS| FE["Streamlit Frontend<br/>(frontend/streamlit_app.py)"]
    FE -->|Auth & OAuth| SB["Supabase Auth<br/>(Email/Password + Google)"]
    FE -->|REST + Bearer JWT| BE["FastAPI Backend<br/>(backend/main.py)"]

    subgraph Backend Services
        BE --> AUTH["JWT Verifier<br/>(JWKS / HS256)"]
        BE --> PARSE["File Parser<br/>(pdfplumber / PyPDF2 / python-docx)"]
        BE --> GROQ["Groq Parser<br/>(llama-3.3-70b-versatile)"]
        BE --> NLP["NLP & Embeddings<br/>(spaCy + MiniLM-L6-v2)"]
        BE --> SCORE["ATS Scorer &<br/>Feedback Engine"]
        BE --> PDF["Report Generator<br/>(Jinja2 + WeasyPrint)"]
    end

    GROQ -->|JSON Extraction| LLM[Groq Cloud API]
    BE -->|Persist / Fetch History| DB["Supabase Postgres<br/>(analyses table)"]
```

---

## 📊 Scoring Breakdown

Each resume is evaluated across five weighted components (`backend/core/config.py`):

| Component | Max Points | Effective Weight | What It Measures |
|---|---:|---:|---|
| **Keywords & Skills** | 25 | 24% | Keyword count, skills count, and fuzzy JD keyword overlap |
| **Skill Validation** | 15 | 16% | Share of listed skills backed by project or experience evidence (substring + semantic similarity) |
| **Content Quality** | 25 | 30% | Action verbs, quantifiable achievements (`%`, `$`, metrics), and grammar |
| **Formatting** | 20 | 15% | Presence of standard sections, bullet point count, and structural completeness |
| **ATS Compatibility** | 15 | 15% | Location/privacy checks, box-drawing/special characters, and section density |

**Adjustments applied to the base score (0–100):**
- **Bonuses:** `+1` to `+2` for ≥80%/≥90% skill validation; `+1` for error-free grammar.
- **Penalties:** `-5`, `-10`, or `-15` when >30%, >50%, or >70% of JD keywords are missing.

---

## 🔌 API Endpoints

All routes under `/api/v1` (except `/health`) require an `Authorization: Bearer <supabase_access_token>` header.

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| `GET` | `/` | No | API metadata and available endpoint list |
| `GET` | `/api/v1/health` | No | Health check reporting loaded spaCy and SentenceTransformer models |
| `POST` | `/api/v1/analyze-resume` | Yes | Upload resume (`pdf`/`doc`/`docx`, max 5 MB) + optional `job_description` form field; returns full `AnalysisResponse` |
| `GET` | `/api/v1/history` | Yes | List the authenticated user's past analyses ordered by newest first |
| `DELETE` | `/api/v1/history/{analysis_id}` | Yes | Delete a specific analysis owned by the authenticated user |
| `POST` | `/api/v1/generate-pdf` | Yes | Generate and stream a combined 4-page PDF report from an `AnalysisResponse` JSON body |
| `GET` | `/api/v1/history/{analysis_id}/pdf` | Yes | Re-generate and stream the PDF report for a saved history entry |

---

## 🧰 Tech Stack

- **Frontend:** Streamlit, Requests, Supabase Python SDK
- **Backend:** FastAPI, Uvicorn, Pydantic, HTTPX, PyJWT (`cryptography`)
- **NLP & ML:** spaCy (`en_core_web_md` with `en_core_web_sm` fallback), Sentence Transformers (`all-MiniLM-L6-v2`), PyTorch (CPU-only in Docker), NumPy, RapidFuzz
- **LLM:** Groq API (`llama-3.3-70b-versatile`)
- **Document Parsing:** pdfplumber, PyPDF2, python-docx, python-magic
- **PDF Generation:** Jinja2, WeasyPrint
- **Auth & Database:** Supabase (Auth + PostgREST)
- **Containerization & Hosting:** Docker, Railway (separate backend & frontend services)

---

## 📁 Project Structure

```text
ai-resume-ats/
├── backend/
│   ├── api/
│   │   ├── auth.py                 # Supabase JWT verification (JWKS + HS256)
│   │   └── routes.py               # FastAPI route handlers (/api/v1/*)
│   ├── core/
│   │   └── config.py               # Env-driven config (CORS, PORT, weights, keys)
│   ├── database/
│   │   └── supabase_db.py          # Async Supabase REST CRUD for analyses history
│   ├── models/
│   │   └── schemas.py              # Pydantic response/request models
│   ├── services/
│   │   ├── ats_scorer.py           # Component & overall ATS scoring engine
│   │   ├── feedback_engine.py      # Prioritized issue & fix generator
│   │   ├── groq_parser.py          # Groq LLM resume & JD structured parsing
│   │   ├── jd_matcher.py           # Fuzzy keyword + semantic JD comparison
│   │   ├── pdf_export.py           # WeasyPrint HTML-to-PDF merger
│   │   ├── recommendation_engine.py# Prioritized recommendation helpers
│   │   ├── report_generator.py     # Jinja2 report context & HTML renderer
│   │   ├── resume_analyzer.py      # End-to-end analysis orchestrator
│   │   └── resume_parser.py        # MIME validation & PDF/DOCX text extraction
│   ├── templates/                  # 4 Jinja2 HTML templates for PDF export
│   ├── utils/
│   │   ├── file_utils.py           # Logging, exceptions, fallback helpers
│   │   └── matching.py             # Skill alias normalization & fuzzy matching
│   └── main.py                     # FastAPI app, CORS, lifespan model loading
├── frontend/
│   ├── .streamlit/
│   │   ├── config.toml             # Streamlit theme & server config
│   │   └── secrets.toml.example    # Local secrets template
│   ├── assets/
│   │   └── styles.css              # Custom styling
│   ├── components/                 # Reusable dashboard UI components
│   ├── services/
│   │   ├── api_client.py           # Backend REST client (BACKEND_URL env/secret)
│   │   └── supabase_client.py      # Email/password & Google OAuth client
│   ├── views/                      # landing, scorer, history, resources pages
│   └── streamlit_app.py            # Streamlit entry point & sidebar navigation
├── jupyter notebooks/              # Research & model experimentation notebooks
├── Dockerfile.backend              # Production FastAPI image (CPU PyTorch + models)
├── Dockerfile.frontend             # Lightweight Streamlit image
├── requirements.txt                # Combined dev dependencies
├── requirements-backend.txt        # Backend-only dependencies
├── requirements-frontend.txt       # Frontend-only dependencies
├── .env.example                    # Environment variable template
├── .dockerignore
├── .gitignore
├── LICENSE                         # MIT License
└── README.md
```

---

## 💻 Local Setup

### 1. Clone the repository

```bash
git clone https://github.com/Rohhitfx/ai-resume-ats.git
cd ai-resume-ats
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
```

### 2. Install dependencies & NLP model

```bash
pip install -r requirements.txt
python -m spacy download en_core_web_md
```

**System libraries for WeasyPrint & `python-magic` (Linux):**

```bash
# Debian / Ubuntu
sudo apt-get update && sudo apt-get install -y \
  libcairo2 libpango-1.0-0 libpangocairo-1.0-0 libpangoft2-1.0-0 \
  libgdk-pixbuf-2.0-0 libffi-dev libmagic1 shared-mime-info

# Fedora
sudo dnf install -y cairo pango gdk-pixbuf2 libffi file-libs
```

### 3. Configure environment variables

```bash
cp .env.example .env
cp frontend/.streamlit/secrets.toml.example frontend/.streamlit/secrets.toml
```

Fill in your Supabase credentials and Groq API key in `.env` (and optionally in `frontend/.streamlit/secrets.toml`).

### 4. Run the backend

```bash
uvicorn backend.main:app --reload --host 0.0.0.0 --port 8000
```

- API base URL: `http://localhost:8000`
- Swagger docs: `http://localhost:8000/docs`

### 5. Run the frontend

In a second terminal (with `.venv` activated):

```bash
streamlit run frontend/streamlit_app.py
```

- App URL: `http://localhost:8501`

---

## 🔐 Environment Variables

| Variable | Service | Required | Default | Description |
|---|---|---|---|---|
| `PORT` | Both | No | `8000` (backend) / `8501` (frontend) | HTTP port injected automatically by Railway |
| `ALLOWED_ORIGINS` | Backend | Yes (prod) | `http://localhost:8501,http://127.0.0.1:8501` | Comma-separated CORS origins allowed by FastAPI |
| `SENTENCE_TRANSFORMER_MODEL` | Backend | No | `all-MiniLM-L6-v2` | Hugging Face SentenceTransformer model name |
| `SUPABASE_URL` | Both | Yes | — | Supabase project URL (`https://<ref>.supabase.co`) |
| `SUPABASE_ANON_KEY` | Both | Yes | — | Supabase public `anon` key (used by frontend auth and backend PostgREST with user JWT + RLS) |
| `SUPABASE_KEY` | Backend | Optional | — | Optional Supabase `service_role` key (if omitted, backend forwards the user's JWT with `SUPABASE_ANON_KEY` so RLS is enforced) |
| `SUPABASE_JWT_SECRET` | Backend | Optional | — | Needed only if your project uses HS256 JWTs (ES256/RS256 use JWKS automatically) |
| `GROQ_API_KEY` | Backend | Yes | — | Groq API key for structured resume & JD parsing |
| `BACKEND_URL` | Frontend | Yes (prod) | `http://localhost:8000` | Public base URL of the FastAPI backend service |
| `AUTH_REDIRECT_URL` | Frontend | Yes (prod) | `http://localhost:8501` | Google OAuth redirect URL (your live Streamlit URL) |

---

## 🚂 Railway Deployment

This repo is configured for two independent Docker-based services on Railway:

1. **Backend service (`backend`)**
   - Dockerfile path: `Dockerfile.backend`
   - Healthcheck path: `/api/v1/health`
   - Required variables: `ALLOWED_ORIGINS`, `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `GROQ_API_KEY` (optional: `SUPABASE_KEY` for `service_role`, `SUPABASE_JWT_SECRET` for HS256)
2. **Frontend service (`frontend`)**
   - Dockerfile path: `Dockerfile.frontend`
   - Healthcheck path: `/_stcore/health`
   - Required variables: `BACKEND_URL`, `AUTH_REDIRECT_URL`, `SUPABASE_URL`, `SUPABASE_ANON_KEY`
3. Generate public domains for both services, then set:
   - Backend `ALLOWED_ORIGINS` = `https://<frontend-domain>`
   - Frontend `BACKEND_URL` = `https://<backend-domain>`
   - Frontend `AUTH_REDIRECT_URL` = `https://<frontend-domain>`
4. Add `https://<frontend-domain>` to **Supabase → Authentication → URL Configuration → Redirect URLs** if using Google OAuth.

> **Never commit `.env` or `secrets.toml`.** Both are excluded via `.gitignore` and `.dockerignore`.

---

## 👤 Author

**Rohit Kailas Lande**
- GitHub: [@Rohhitfx](https://github.com/Rohhitfx)
- Email: [rohhitlandefx@gmail.com](mailto:rohhitlandefx@gmail.com)

---

## 📄 License

This project is licensed under the [MIT License](./LICENSE).
