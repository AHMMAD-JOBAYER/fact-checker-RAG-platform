# syntax=docker/dockerfile:1.6

FROM python:3.13-slim AS base

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    UV_SYSTEM_PYTHON=1 \
    UV_PROJECT_ENVIRONMENT=/app/.venv

# Install uv
RUN pip install --no-cache-dir uv

WORKDIR /app

# -------------------------------
# Builder stage
# -------------------------------
FROM base AS builder

WORKDIR /app

# Copy dependency files
COPY pyproject.toml uv.lock ./

# Install dependencies into virtual environment
RUN mkdir -p /app && uv sync --frozen --no-dev

# Pre-download SentenceTransformer model
# (Uses the same virtual environment to cache the model)
RUN . .venv/bin/activate && python -c "\
from sentence_transformers import SentenceTransformer; \
SentenceTransformer('sentence-transformers/LaBSE')"

# -------------------------------
# Final runtime image
# -------------------------------
FROM base AS final

WORKDIR /app

# Copy venv (with dependencies and pre-downloaded model)
COPY --from=builder /app/.venv /app/.venv

# Add venv to PATH
ENV PATH="/app/.venv/bin:$PATH"

# Copy source code
COPY . .

# Expose port
EXPOSE 8000

# Run FastAPI app
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
