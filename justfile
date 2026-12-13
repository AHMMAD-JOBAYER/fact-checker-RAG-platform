# Fact-Checker RAG Platform — Root Task Runner

# Install dependencies across all three services
install-all:
    cd news_gathering_api && just install
    cd fact_checker_api && just install
    cd fact_checker_frontend && just install

# --- News Gathering API (port 8000) ---

news-dev:
    cd news_gathering_api && just dev

news-start:
    cd news_gathering_api && just start

fetch-news:
    cd news_gathering_api && just fetch

news-status:
    cd news_gathering_api && just status

# --- Fact Checker API (port 8001) ---

checker-dev:
    cd fact_checker_api && just dev

checker-start:
    cd fact_checker_api && just start

checker-health:
    cd fact_checker_api && just health

checker-models:
    cd fact_checker_api && just models

# --- Frontend (port 5173) ---

frontend-dev:
    cd fact_checker_frontend && just dev

frontend-build:
    cd fact_checker_frontend && just build

frontend-check:
    cd fact_checker_frontend && just check

frontend-lint:
    cd fact_checker_frontend && just lint

# --- Benchmark ---

benchmark-plots:
    cd benchmark && python generate_results.py
