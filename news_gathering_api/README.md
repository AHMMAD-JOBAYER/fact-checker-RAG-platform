# News Gathering API

Automated Bangla RSS news ingestion, HTML article extraction, and semantic vector indexing service powered by **FastAPI**, **`curl_cffi`**, **BeautifulSoup4**, **`sentence-transformers/LaBSE`**, and **ChromaDB**.

## Responsibilities

1. **Scheduled RSS Ingestion**: Polls configured Bangla news feeds (`Prothom Alo`, `JagoNews24`, `Kaler Kantho` in `feeds.py`) on startup and every `FETCH_INTERVAL_SECONDS` (default `300s`).
2. **Anti-Bot Fetching & Cleaning**: Uses `curl_cffi` (`impersonate="chrome"`) to fetch full article HTML, then strips `<script>`, `<style>`, `<header>`, `<footer>`, `<nav>`, `<aside>`, `<form>`, `<iframe>`, and `<img>` tags with `BeautifulSoup4` to extract clean paragraph text.
3. **Deduplication & Indexing**: Checks ChromaDB by article `link`/`guid` before embedding `Title + Article` with `sentence-transformers/LaBSE` (768-dimensional cross-lingual embeddings) into persistent local storage.
4. **Semantic Search Endpoint**: Exposes `GET /search` for cosine-distance similarity lookup by the Fact Checker API.

## API Endpoints

| Method | Endpoint | Description |
| --- | --- | --- |
| `GET` | `/` | Health check |
| `GET` | `/status` | Returns ChromaDB collection name and indexed article count |
| `POST` | `/fetch_now` | Manually triggers an immediate RSS fetch and indexing pass |
| `GET` | `/search?query_text=...&n_results=5` | Semantic similarity search returning `id`, `title`, `link`, `pubDate`, `distance`, and `document_snippet` |

## Environment Variables

Copy `.env.example` to `.env`:

```env
CHROMADB_PATH=./chroma_db_data
COLLECTION_NAME=news_articles
FETCH_INTERVAL_SECONDS=300
```

## Running Locally

```bash
# Install dependencies (Python >=3.13, uv)
just install

# Start development server with auto-reload (port 8000)
just dev

# Trigger a manual feed fetch / check indexed count
just fetch
just status
```

## Docker

A multi-stage `Dockerfile` is included that pre-downloads `sentence-transformers/LaBSE` into the image:

```bash
docker build -t news-gathering-api .
docker run -p 8000:8000 -v $(pwd)/chroma_db_data:/app/chroma_db_data news-gathering-api
```
