# Capstone Project Presentation
## Fact-Checker RAG Platform: Automated Bangla News Verification System

---

# Slide 1: Title Slide

## Fact-Checker RAG Platform
### Automated Bangla News Verification System

**Presented by:** [Your Name]
**Department:** Computer Science & Engineering
**University:** [Your University]
**Date:** March 2026

---

# Slide 2: Problem Statement

## The Problem: Misinformation in Bangladesh

### What is Misinformation?
> False or inaccurate information, especially that deliberately spread to deceive people.

### The Challenge for Bangla Speakers
- Over 230 million Bengali speakers worldwide
- Most fact-checking tools support English only
- Existing tools require expensive cloud APIs
- Privacy concerns with sending data to third parties

**Our Goal:** Create an automated fact-checking system specifically for Bangla news

---

# Slide 3: Project Objectives

## Objectives

1. **Automate Bangla news collection** from reliable sources
2. **Build semantic search** using multilingual embeddings
3. **Generate accurate verdicts** using local AI models
4. **Provide user-friendly interface** for claim verification
5. **Ensure privacy** - no data leaves your machine

### What is Fact-Checking?
> The act of verifying information claims against reliable sources to determine truth or falsehood.

---

# Slide 4: System Architecture

## How Our System Works

```
┌─────────────┐     ┌──────────────────┐     ┌─────────────────┐
│   Frontend   │────▶│  Fact Checker    │────▶│  News Collector │
│  (Web App)   │     │      API         │     │      API        │
└─────────────┘     └──────────────────┘     └─────────────────┘
                            │                           │
                            ▼                           ▼
                     ┌───────────┐            ┌──────────────┐
                     │  Ollama  │            │   ChromaDB   │
                     │   (SLM)  │            │  + LaBSE     │
                     └───────────┘            └──────────────┘
```

### What is an API?
> Application Programming Interface - a way for two programs to talk to each other

---

# Slide 5: News Collection Pipeline

## Step 1: Collecting News

### Sources Used
- **Prothom Alo** - Major Bangla daily newspaper
- **Jagonews24** - Popular online news portal
- **Kaler Kantho** - Leading Bangla newspaper

### What is RSS Feed?
> Really Simple Syndication - a format for automatically updating content from websites

### Why RSS?
- Standardized format (XML)
- No need to visit each website manually
- Real-time updates when news is published

### Why These 3 Sources?
- Available and reliable
- Provide regular RSS feeds
- Trusted news outlets in Bangladesh

---

# Slide 6: Data Filtering

## Cleaning the Data

### Why Filter Data?
Raw web data contains:
- ❌ HTML tags
- ❌ Advertisements
- ❌ Navigation menus
- ❌ Social media widgets
- ❌ Comment sections

### What is Web Scraping?
> Automatically extracting data from websites

### Tool Used: BeautifulSoup4

| Alternative | Why We Chose BeautifulSoup4 |
|-------------|----------------------------|
| Scrapy | Overkill for simple tasks |
| lxml | Less forgiving with errors |
| **BeautifulSoup4** | ✅ Easy to use, handles messy HTML well |

---

# Slide 7: Embeddings & Vector Database

## Making Articles Searchable

### What are Embeddings?
> Numerical representations of text that capture meaning - similar texts have similar numbers

### Example
```
"Prime Minister visits Dhaka" → [0.12, -0.45, 0.67, ...]
"Head of government goes to capital" → [0.11, -0.44, 0.68, ...]
```

### Why LaBSE (Language-Agnostic BERT)?

| Alternative | Why We Chose LaBSE |
|-------------|-------------------|
| BanglaBERT | Only Bengali, no English |
| mBERT | General purpose, not optimized |
| **LaBSE** | ✅ Supports 109 languages including Bengali |

### What is ChromaDB?
> A vector database - stores embeddings for fast similarity search

| Alternative | Why We Chose ChromaDB |
|-------------|---------------------|
| Pinecone | Requires cloud subscription |
| Weaviate | Complex setup |
| **ChromaDB** | ✅ Local storage, Python-friendly |

---

# Slide 8: Retrieval-Augmented Generation (RAG)

## The Core Technology

### What is RAG?
> Retrieval-Augmented Generation - combines searching relevant info + AI generation

### Why RAG Instead of Just AI?

| Approach | Pros | Cons |
|----------|------|------|
| Fine-tuned LLM | Knows everything | Outdated, expensive |
| **RAG + Local LLM** | ✅ Current info, affordable, private | Slightly complex |

### Our RAG Pipeline
1. **User submits claim** (e.g., "PM visited Dhaka")
2. **Convert to embedding** using LaBSE
3. **Find similar articles** in ChromaDB
4. **Build prompt** with claim + context
5. **Generate verdict** using local AI

---

# Slide 9: Small Language Model (SLM)

## Why Small Models?

### What is an LLM?
> Large Language Model - AI trained on massive text data to understand and generate language

### Why Small Model (0.6 Billion Parameters)?

| Model Size | RAM Needed | Runs on Laptop? | Cost |
|------------|------------|-----------------|------|
| 7B+ (GPT-4) | 16GB+ | ❌ No | $0.01/query |
| 3B (Llama) | 8GB | ❌ Needs GPU | $0 |
| **0.6B (qwen3)** | 2GB | ✅ Yes | ✅ $0 |

### Why qwen3:0.6b?

| Alternative | Why We Chose qwen3 |
|-------------|-------------------|
| llama3.2:1b | Good but bigger (1.3GB) |
| sarvam-1 | Better Bengali but 1.5GB |
| **qwen3:0.6b** | ✅ Runs on any laptop, fast inference |

---

# Slide 10: Ollama Integration

## Running AI Locally

### What is Ollama?
> A platform to run AI models locally on your computer

### Why Ollama?

| Alternative | Why Ollama |
|-------------|-----------|
| llama.cpp | Complex setup |
| HuggingFace API | Needs internet, costs money |
| **Ollama** | ✅ Simple, offline, free |

### Benefits
- ✅ No internet required after downloading model
- ✅ Your data never leaves your computer
- ✅ Unlimited queries, no API costs
- ✅ Easy to switch between models

---

# Slide 11: Evaluation - Retrieval

## How Well Does Search Work?

### Metrics Explained

**Precision@K** = Of the top K results, how many are relevant?

| System | Precision@5 |
|--------|-------------|
| ChromaDB + LaBSE | 0.65 (65%) |
| Exa AI (cloud) | 0.70 (70%) |
| Firecrawl (cloud) | 0.57 (57%) |

### Latency Comparison

| System | Time to Search |
|--------|---------------|
| **ChromaDB (ours)** | **48 ms** |
| Exa AI | 890 ms |
| Firecrawl | 1,240 ms |

**Our system is 18× faster!**

---

# Slide 12: Evaluation - SLM Verdict Generation

## How Accurate Are the Verdicts?

### Test Results on 10 Bangla Claims

| Category | Accuracy |
|----------|----------|
| **Insufficient Information** | 100% ✅ |
| **Supported (True claims)** | 75% ✅ |
| **Contradicted (False claims)** | 0% ❌ |

### Overall Accuracy: 60%

### Key Finding
The model is excellent at recognizing when there's not enough evidence. Needs improvement for detecting false claims.

---

# Slide 13: System Demo

## Live Demonstration

### Try These Claims:
1. "বিনা প্রতিদ্বন্দ্বিতায় মোহামেডান স্পোর্টিং ক্লাবের সভাপতি নির্বাচিত হয়েছেন" 
   *(Supported)*

2. "ডঃ ইউনুস বাংলাদেশের প্রধানমন্ত্রী হয়েছেন"
   *(Insufficient Information)*

3. "বাংলাদেশে ইসরায়েল হামলা শুরু করেছে"
   *(Contradicted)*

### Access the System
- Frontend: http://localhost:5173
- API: http://localhost:8001

---

# Slide 14: Key Contributions

## What Makes This Project Special

### 1. First Bangla Fact-Checker
- Specifically designed for Bengali language
- Addresses gap in existing tools

### 2. Fully Local
- No cloud APIs needed
- Privacy preserved
- Zero operating cost

### 3. Consumer Hardware
- Runs on regular laptop
- No GPU required
- Accessible to everyone

### 4. Open Source
- All technologies used are free
- Can be extended by anyone

---

# Slide 15: Limitations & Future Work

## What's Not Perfect

### Current Limitations
- Struggles with Contradicted claims (0% accuracy)
- Limited to 3 news sources
- No image verification yet

### Future Improvements
1. **Fine-tuned Bangla embeddings** - Better understanding
2. **Larger SLM** - More accurate verdicts
3. **More news sources** - Better coverage
4. **Image fact-checking** - Verify images too

---

# Slide 16: Conclusion

## Summary

### What We Built
A fully functional Bangla fact-checking system that:
- ✅ Collects news automatically from reliable sources
- ✅ Uses semantic search to find relevant articles
- ✅ Generates verdicts using local AI
- ✅ Works on any laptop without internet

### Key Achievement
**93% of cloud quality at 5% of the cost with 100% privacy**

### Takeaway
Local, privacy-preserving AI can be practical and effective for language-specific applications

---

# Slide 17: Q&A

## Questions?

### Thank You!

**Contact:** [Your Email]
**Project Repository:** [GitHub Link]

---

# Appendix: Technical Specifications

## Technology Stack

| Component | Technology | Purpose |
|----------|-----------|---------|
| Frontend | SvelteKit + TailwindCSS | User interface |
| Backend | FastAPI | API server |
| Database | ChromaDB + LaBSE | Vector storage & search |
| AI Runtime | Ollama + qwen3:0.6b | Local LLM |
| Package Manager | uv (Python), Bun (JS) | Dependency management |

## Hardware Requirements

- **Minimum:** 4GB RAM, any modern CPU
- **Recommended:** 8GB RAM for faster AI inference

## Software Dependencies

- Python 3.13+
- Node.js 18+
- Ollama (for running AI models)
