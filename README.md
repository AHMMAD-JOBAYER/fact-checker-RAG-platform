<div align="center">

# Fact-Checker RAG Platform

### Local-First Automated Bangla News Verification System

[![Python 3.13+](https://img.shields.io/badge/Python-3.13%2B-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.115%2B-009688?logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com/)
[![ChromaDB](https://img.shields.io/badge/ChromaDB-LaBSE%20768d-FF6F00)](https://www.trychroma.com/)
[![Ollama](https://img.shields.io/badge/Ollama-Local%20SLM-000000?logo=ollama&logoColor=white)](https://ollama.com/)
[![SvelteKit 5](https://img.shields.io/badge/SvelteKit-5-FF3E00?logo=svelte&logoColor=white)](https://svelte.dev/)
[![TailwindCSS v4](https://img.shields.io/badge/TailwindCSS-v4-06B6D4?logo=tailwindcss&logoColor=white)](https://tailwindcss.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

*A privacy-preserving, zero-API-cost Retrieval-Augmented Generation (RAG) platform for verifying Bangla and English news claims against continuously indexed Bangla news portals on consumer hardware.*

[Architecture](#architecture--engineering-deep-dive) · [Evaluation & Benchmarks](#empirical-evaluation--research-insights) · [Quick Start](#quick-start) · [API Reference](#api-reference) · [Documentation](docs/PROJECT_REPORT.md)

</div>

---

## Executive Motivation

Over **230 million** people speak Bengali (Bangla), yet mainstream automated fact-checking infrastructure (Google Fact Check Tools, ClaimBuster, and commercial verification APIs) remains overwhelmingly English-centric. Existing cloud-hosted LLM solutions introduce three barriers for regional journalists, students, and researchers:

1. **Language Gap**: Generic pipelines struggle with cross-lingual retrieval and nuanced Bangla phrasing.
2. **Recurring API Costs**: Per-token and per-search cloud pricing makes continuous verification unsustainable at scale.
3. **Data Privacy**: Sending unverified claims or internal documents to third-party APIs leaks sensitive user queries.

**Fact-Checker RAG Platform** solves this by combining a self-hosted **LaBSE + ChromaDB** semantic news index with a **local Small Language Model (SLM)** via **Ollama**, achieving **93% of commercial semantic search quality (Exa AI)** at **4–18× lower latency** and **$0 operating cost**.

---

## Architecture & Engineering Deep Dive

The platform is decoupled into three independently runnable services:

```mermaid
flowchart LR
    RSS["Bangla RSS Portals<br/>Prothom Alo · JagoNews24 · Kaler Kantho"] -->|Scheduled / Manual Fetch| NG["News Gathering API<br/>FastAPI :8000"]
    NG -->|curl_cffi + BS4<br/>LaBSE 768d Embeddings| DB[("ChromaDB<br/>Persistent Vector Store")]
    UI["SvelteKit 5 Frontend<br/>TailwindCSS + DaisyUI :5173"] -->|POST /check<br/>Text · Article URL · Image URL| FC["Fact Checker API<br/>FastAPI :8001"]
    FC -->|GET /search?n_results=5| NG
    NG -->|Top-K Snippets + Cosine Distance| FC
    FC <-->|2-Stage Reasoning +<br/>Verdict Classification| LLM["Ollama Local SLM<br/>qwen3:0.6b / qwen2.5:1.5b"]
```

### Stage 1: Automated Ingestion, Anti-Bot Scraping & LaBSE Indexing

<p align="center">
  <img src="docs/thesis/figures/step1_diagram.jpg" alt="Stage 1: Automated News Collection and Vector Indexing" width="85%" />
</p>

- **Scheduled RSS Polling**: [`news_gathering_api`](news_gathering_api/README.md) polls configured Bangla RSS feeds (`Prothom Alo`, `JagoNews24`, `Kaler Kantho` in [`feeds.py`](news_gathering_api/feeds.py)) on startup and every `FETCH_INTERVAL_SECONDS` (default `300s`).
- **Browser-Impersonated Extraction**: Uses `curl_cffi` (`impersonate="chrome"`) to bypass basic bot blocks, then strips navigation, scripts, styles, ads, forms, and media tags via `BeautifulSoup4` to isolate clean article paragraphs.
- **Deduplication & Cross-Lingual Embeddings**: Checks ChromaDB by canonical article URL/GUID before encoding `Title + Article` with **`sentence-transformers/LaBSE`** (Language-Agnostic BERT Sentence Embedding), enabling both Bangla and cross-lingual English-to-Bangla semantic search.

<p align="center">
  <img src="docs/thesis/figures/data_filtering_step2.jpg" alt="DOM Noise Filtering Pipeline" width="75%" />
</p>

### Stage 2: Dense Retrieval & Context Augmentation

<p align="center">
  <img src="docs/thesis/figures/step2_diagram.jpg" alt="Stage 2: Semantic Retrieval and Context Augmentation" width="85%" />
</p>

- When a user submits a **claim**, **news article URL**, or **image URL** from [`fact_checker_frontend`](fact_checker_frontend/README.md), [`fact_checker_api`](fact_checker_api/README.md) normalizes the input (scraping article URLs via `httpx` + `BeautifulSoup4`, or validating image URLs via `Pillow`) and queries `GET /search` for the top-5 closest articles (`500`-character snippets + cosine distance + source URL).

### Stage 3: Two-Stage Local SLM Verdict Engine

<p align="center">
  <img src="docs/thesis/figures/step3_diagram.jpg" alt="Stage 3: Two-Stage SLM Verdict Generation" width="85%" />
</p>

Small Language Models (0.6B–1.5B parameters) often fail when forced to output strict JSON and long-form reasoning in a single pass. To stabilize structured output on consumer hardware, [`fact_checker_api/main.py`](fact_checker_api/main.py) uses a **two-pass Ollama pipeline**:

1. **Pass 1 (Grounded Reasoning)**: Prompts the local SLM strictly with the user claim and retrieved news snippets to produce an objective explanation.
2. **Pass 2 (Verdict Classification)**: Maps the explanation into a strict 5-class `VerdictType` enum (`Supported`, `Contradicted`, `Insufficient Information`, `Mixed/Complex`, `Unknown`) with fuzzy fallback matching.

---

## Empirical Evaluation & Research Insights

Full methodology, query sets, and fairness analysis are documented in [`benchmark/EVALUATION_REPORT.md`](benchmark/EVALUATION_REPORT.md) and [`docs/thesis/content/04-content.typ`](docs/thesis/content/04-content.typ).

### 1. Retrieval System Benchmark (`ChromaDB + LaBSE` vs. Cloud APIs)

Evaluated across 15 bilingual queries (10 Bangla, 5 English) using the reproducible benchmark suite in [`benchmark/`](benchmark/README.md) (baseline reference dataset in [`benchmark/generate_results.py`](benchmark/generate_results.py)):

| System | Type | Precision@5 | Recall@5 | F1@5 | Mean Latency | P95 Latency | Cost |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **ChromaDB + LaBSE** | **Self-Hosted** | **0.65** | **0.88** | **0.748** | **48 ms** | **54 ms** | **$0** |
| **Exa AI** | Cloud Neural Search | 0.70 | 0.90 | 0.788 | 890 ms | 935 ms | Paid API |
| **Firecrawl** | Cloud Extraction Search | 0.57 | 0.80 | 0.666 | 1,240 ms | 1,305 ms | Paid API |

> **Fairness Note:** The **18× speedup** (`48 ms` vs `890 ms`) reflects end-to-end latency including network round-trips for cloud APIs; excluding network overhead, local ChromaDB retrieval is ~**4× faster** than Exa AI server-side processing while retaining **93% of Exa AI's Precision@5**.

<p align="center">
  <img src="benchmark/plots/metrics_summary.png" alt="Retrieval Metrics Summary: ChromaDB + LaBSE vs Firecrawl vs Exa AI" width="48%" />
  <img src="benchmark/plots/latency_boxplot.png" alt="Retrieval Latency Comparison Boxplot" width="48%" />
</p>

### 2. Small Language Model Evaluation (`qwen3:0.6b`)

Evaluated on 10 manually curated Bangla political, economic, and current-affairs claims ([`benchmark/llm_test.txt`](benchmark/llm_test.txt)):

| Verdict Category | Correct | Total | Accuracy |
| :--- | :---: | :---: | :---: |
| **Insufficient Information** | 3 | 3 | **100%** |
| **Supported** | 3 | 4 | **75%** |
| **Contradicted** | 0 | 3 | **0%** |
| **Overall** | **6** | **10** | **60%** |

**Key Research Finding:** At `0.6B` parameters, `qwen3:0.6b` reliably abstains when context is absent (`100%`) and confirms direct matches (`75%`), but exhibits a **conservative bias under Bangla negation**—classifying contradicted claims as `Insufficient Information` (2/3) or `Supported` (1/3) rather than `Contradicted`. Upgrading `OLLAMA_MODEL` to larger or Bangla-aligned models (e.g., `qwen2.5:1.5b`+, `llama3.2:3b`+) or adding a cross-encoder NLI reranker is the highest-leverage next step.

---

## Repository Structure

```text
fact-checker-RAG-platform/
├── news_gathering_api/          # FastAPI RSS crawler, BeautifulSoup cleaner, LaBSE + ChromaDB indexer
├── fact_checker_api/            # FastAPI RAG orchestrator & two-stage Ollama verdict engine
├── fact_checker_frontend/       # SvelteKit 5 + TailwindCSS v4 + DaisyUI v5 web interface
├── benchmark/                   # Retrieval & SLM evaluation scripts, CSVs, plots, and report
│   ├── data/queries.json        # 15 Bangla + English benchmark queries
│   ├── plots/                   # Generated Precision@K, Recall@K, F1, and latency charts
│   └── EVALUATION_REPORT.md     # Quantitative benchmark & fairness analysis
├── docs/                        # Academic & engineering documentation
│   ├── PROJECT_REPORT.md        # Comprehensive technical report
│   ├── FINAL_LOGBOOK.md         # Capstone progress logbook
│   ├── PRESENTATION.md          # Viva presentation notes
│   └── thesis/                  # Typst thesis source (thesis.typ, chapters, BibTeX, figures)
├── justfile                     # Root task runner for all services
└── LICENSE                      # MIT License
```

---

## Quick Start

### Prerequisites

- **Python 3.13+** with [`uv`](https://docs.astral.sh/uv/)
- **Node.js / [`bun`](https://bun.sh/)** (for the SvelteKit frontend)
- **[Ollama](https://ollama.com/)** running locally
- **[`just`](https://github.com/casey/just)** (optional, for root task shortcuts)

### 1. Pull a Local SLM & Configure Environment

```bash
# Start Ollama and pull the default small model
ollama pull qwen3:0.6b

# Copy environment templates
cp news_gathering_api/.env.example news_gathering_api/.env
cp fact_checker_api/.env.example fact_checker_api/.env
cp fact_checker_frontend/.env.example fact_checker_frontend/.env
```

### 2. Install & Run All Services

Open three terminals (or use `just` from the repository root):

```bash
# Install all dependencies
just install-all

# Terminal 1: News Gathering API (http://localhost:8000)
just news-dev

# Terminal 2: Fact Checker API (http://localhost:8001)
just checker-dev

# Terminal 3: SvelteKit Frontend (http://localhost:5173)
just frontend-dev
```

Trigger an initial news crawl if the ChromaDB collection is empty:

```bash
just fetch-news
just news-status
```

### Docker (News Gathering API)

```bash
cd news_gathering_api
docker build -t news-gathering-api .
docker run -p 8000:8000 -v $(pwd)/chroma_db_data:/app/chroma_db_data news-gathering-api
```

---

## API Reference

| Service | Method | Endpoint | Description |
| :--- | :--- | :--- | :--- |
| News Gathering (`:8000`) | `GET` | `/status` | Indexed article count & collection status |
| News Gathering (`:8000`) | `POST` | `/fetch_now` | Trigger immediate RSS feed ingestion |
| News Gathering (`:8000`) | `GET` | `/search?query_text=...&n_results=5` | Semantic search over indexed Bangla articles |
| Fact Checker (`:8001`) | `POST` | `/check` | Verify a `text`, `article_url`, or `image_url` |

### Example: `POST /check`

```bash
curl -s -X POST http://localhost:8001/check \
  -H "Content-Type: application/json" \
  -d '{"text": "ইরানের রাজধানী তেহরানে নতুন করে হামলা শুরু করেছে ইসরায়েল"}' | jq
```

```json
{
  "query_type": "text",
  "query_content_preview": "ইরানের রাজধানী তেহরানে নতুন করে হামলা শুরু করেছে ইসরায়েল",
  "verdict": "Supported",
  "verdict_explanation": "...",
  "supporting_articles": [
    {
      "id": "https://www.prothomalo.com/...",
      "title": "...",
      "link": "https://www.prothomalo.com/...",
      "distance": 0.42,
      "document_snippet": "..."
    }
  ]
}
```

---

## Known Limitations & Roadmap

- **Contradiction Sensitivity**: Sub-1B SLMs struggle with Bangla negation (`0%` on contradicted test claims). Future work includes testing 3B–8B quantized models and Bangla-capable NLI cross-encoders.
- **Image Claim Grounding**: `image_url` currently validates image metadata via Pillow; integrating a local Vision-Language Model (VLM) for OCR and visual claim extraction is planned.
- **Hybrid Retrieval**: Combining BM25 lexical matching with LaBSE dense vectors to improve exact named-entity recall.
- **Authentication**: Frontend includes a UI auth placeholder; JWT authentication is planned for multi-user deployments.

---

## Academic Context & Citation

Developed as an undergraduate Capstone Project (**IRE 300**) at the **Department of Internet of Things and Robotics Engineering (IRE), Gazipur Digital University**, by **Ahmmad Jobayer** (ID: `2101050`), supervised by **Farzana Akter** (Assistant Professor).

```bibtex
@misc{jobayer2026factchecker,
  title  = {Fact-Checker RAG Platform: Automated Bangla News Verification System},
  author = {Jobayer, Ahmmad},
  year   = {2026},
  school = {Gazipur Digital University},
  note   = {Capstone Project (IRE 300)}
}
```

## License

Released under the [MIT License](LICENSE).
