# Fact Checker API

RAG orchestration and local Small Language Model (SLM) verdict service built with **FastAPI**, **Ollama**, **BeautifulSoup4**, and **Pillow**.

## How It Works

1. **Input Parsing (`POST /check`)**: Accepts one of:
   - `text`: Direct claim text (Bangla or English)
   - `article_url`: Scrapes and cleans the target article body before querying
   - `image_url`: Downloads and validates image metadata/dimensions via Pillow (passes placeholder context to the verdict prompt)
2. **Dense Retrieval**: Queries `news_gathering_api` (`GET /search`) for the top-`5` semantically similar Bangla news articles.
3. **Two-Stage Local SLM Verdict**:
   - **Pass 1 (Reasoning)**: Prompts the configured Ollama model (`OLLAMA_MODEL`, e.g., `qwen3:0.6b`) with the claim and retrieved article snippets to generate a grounded explanation.
   - **Pass 2 (Classification)**: Classifies the explanation into one of five `VerdictType` enum values:
     - `Supported`
     - `Contradicted`
     - `Insufficient Information`
     - `Mixed/Complex`
     - `Unknown`

## API Endpoints

| Method | Endpoint | Description |
| --- | --- | --- |
| `GET` | `/` | Health check |
| `POST` | `/check` | Fact-checks `text`, `article_url`, or `image_url` and returns verdict, explanation, and supporting articles |

### Example Request

```bash
curl -s -X POST http://localhost:8001/check \
  -H "Content-Type: application/json" \
  -d '{"text": "ইরানের রাজধানী তেহরানে নতুন করে হামলা শুরু করেছে ইসরায়েল"}'
```

## Environment Variables

Copy `.env.example` to `.env`:

```env
NEWS_COLLECTOR_API_URL=http://localhost:8000
OLLAMA_MODEL=qwen3:0.6b
```

## Running Locally

```bash
# Ensure Ollama is running and pull a model
ollama pull qwen3:0.6b

# Install dependencies (Python >=3.13, uv)
just install

# Start development server with auto-reload (port 8001)
just dev
```
