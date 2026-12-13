# RAG Retrieval & SLM Benchmark

Evaluation suite comparing the local **ChromaDB + LaBSE** retrieval pipeline against commercial cloud search APIs (**Exa AI** and **Firecrawl**), alongside manual Bangla claim evaluation for the local Small Language Model (`qwen3:0.6b`).

See [`EVALUATION_REPORT.md`](EVALUATION_REPORT.md) for the full methodology, fairness analysis, and metrics tables.

## Quick Start

```bash
# Install dependencies
uv sync

# Generate baseline CSV results and matplotlib plots
python generate_results.py

# Run live retrieval evaluation (requires FIRECRAWL_API_KEY / EXA_API_KEY in .env)
python -m src.evaluator

# Regenerate plots from CSV results
python -m src.plotter
```

## Structure

```text
benchmark/
├── data/queries.json          # 15 Bangla + English test queries with topic keywords
├── llm_test.txt               # 10 manually curated Bangla claims for SLM verdict testing
├── src/
│   ├── evaluator.py           # Precision@K, Recall@K, F1, and latency evaluator
│   ├── plotter.py             # Matplotlib / Seaborn visualization generator
│   └── retrievers/            # Retriever base interface
├── generate_results.py        # Reproducible baseline dataset & plot generator
├── results/                   # retrieval_metrics.csv and latency_metrics.csv
├── plots/                     # Generated PNG charts
└── EVALUATION_REPORT.md       # Complete quantitative evaluation report
```
