# Fact-Checker RAG Platform: Automated Bangla News Verification System

---

## 1. Introduction

In the digital age, the proliferation of misinformation poses a significant challenge to societies worldwide. With the rise of social media and online news platforms, false information can spread rapidly across the globe within minutes. This phenomenon affects all languages and regions, but speakers of low-resource languages face particular disadvantages as most automated fact-checking tools are designed primarily for English and other high-resource languages.

Bangladesh, with over 230 million Bengali (Bangla) speakers, represents one of the largest language communities affected by this gap. The lack of Bangla-specific fact-checking tools leaves millions of users vulnerable to misinformation without accessible verification mechanisms. Most existing solutions rely on cloud-based APIs that incur ongoing costs, require internet connectivity, and raise privacy concerns by sending user data to third-party services.

This project addresses these challenges by developing a **Fact-Checker RAG Platform** - an automated fact-checking system specifically designed for Bangla news content. The platform implements **Retrieval-Augmented Generation (RAG)** architecture, combining modern natural language processing techniques with local, privacy-preserving large language models. Unlike cloud-based solutions, this platform runs entirely on consumer-grade hardware, making it accessible for educational institutions, researchers, and individual users who need cost-effective, privacy-aware fact-checking capabilities.

The system automatically collects news articles from Bangla RSS feeds, stores them in a vector database for semantic search, and uses large language models to verify claims against the retrieved context. By supporting multiple LLM backends including both Ollama (local) and HuggingFace (cloud-optional), the platform provides flexibility for different use cases and hardware configurations.

---

## 2. Problem Statements

Despite advancements in natural language processing and fact-checking technology, several critical problems remain unaddressed for Bangla language users:

### Problem Statement 1: Lack of Bangla Fact-Checking Tools
Most automated fact-checking APIs (such as Google Fact Check, ClaimBuster, and Factmata) primarily support English and other high-resource languages. Users seeking to verify Bangla claims have no accessible automated tools specifically designed for their language.

### Problem Statement 2: Cost and Privacy Concerns
Existing cloud-based fact-checking solutions require ongoing API costs and demand that users send their data to third-party services. This creates financial barriers for students, researchers, and small organizations while simultaneously raising privacy concerns about sensitive or personal information being processed externally.

### Problem Statement 3: Limited Semantic Understanding
Generic multilingual large language models often fail to understand nuanced Bangla text effectively. These models show limited semantic understanding when processing Bengali claims, leading to incorrect or inconsistent verdicts.

### Problem Statement 4: Insufficient Context in Verification
Traditional fact-checking systems may retrieve only partial article content, limiting the LLM's ability to make accurate verifications. Incomplete context leads to unreliable fact-checking results.

---

## 3. Research Questions

Based on the problem statements identified, this research aims to address the following questions:

### Research Question 1 (For Problem Statement 1)
How can we develop an automated fact-checking system that effectively processes Bangla language claims against a corpus of Bangla news articles?

### Research Question 2 (For Problem Statement 2)
Can a fully local, privacy-preserving fact-checking platform using open-source components provide accurate verification results comparable to cloud-based solutions?

### Research Question 3 (For Problem Statement 3)
Which large language models (local or cloud-based) provide the best semantic understanding for Bangla language fact-checking, and how can we integrate multiple model options?

### Research Question 4 (For Problem Statement 4)
What is the optimal amount of context (article snippet size) that should be retrieved from the knowledge base to ensure accurate fact-checking results?

---

## 4. Objectives

The primary objectives of this project are:

### General Objective
To develop an automated, privacy-preserving fact-checking platform for Bangla news content using Retrieval-Augmented Generation (RAG) architecture with flexible LLM backend support.

### Specific Objectives

1. **To build an automated news collection pipeline** that monitors Bangla RSS feeds, fetches full article content, and stores them in a vector database for semantic search.

2. **To implement semantic search functionality** using language-agnostic sentence embeddings (LaBSE) that can effectively match user claims against stored Bangla news articles.

3. **To create a fact-checking engine** that uses large language models to generate verdicts based on retrieved context, with support for both local (Ollama) and cloud (HuggingFace) LLM backends.

4. **To develop a user-friendly web interface** that allows users to submit claims via text, images, or article URLs and receive detailed fact-checking results.

5. **To implement flexible model switching** that enables users to compare different LLM models without code changes, supporting models like qwen2.5:1.5b, llama3.2:1b, and sarvam-1.

6. **To optimize context retrieval** by increasing article snippet sizes from 500 to 2000 characters for better LLM understanding.

---

## 5. Literature Review

### 5.1 Retrieval-Augmented Generation (RAG)

Retrieval-Augmented Generation was introduced by Lewis et al. (2020) as a method to enhance large language model outputs by incorporating external knowledge. The RAG architecture combines two main components:

- **Retriever**: Finds relevant documents from a knowledge base using semantic similarity
- **Generator**: Produces output conditioned on both the original input and retrieved content

For fact-checking applications, RAG provides crucial benefits that address limitations of standalone language models:

- **Reduces Hallucination**: By grounding responses in factual sources, RAG minimizes fabricated information
- **Enables Attribution**: Users can trace conclusions back to specific evidence
- **Current Information**: Unlike static models, RAG can access up-to-date information from the knowledge base
- **Transparency**: The retrieval process provides insight into what information informed the verdict

Recent studies have demonstrated RAG's effectiveness in various domains including medical question answering, legal document analysis, and news verification. The architecture has proven particularly valuable for domain-specific applications where accuracy and source attribution are critical.

### 5.2 Bangla Natural Language Processing

Several significant initiatives have advanced Bangla language processing in recent years:

**Embedding Models:**
- **LaBSE (Language-Agnostic BERT Sentence Embedding)**: Developed by Google, supports 109 languages including Bengali with 768-dimensional sentence embeddings
- **BanglaBERT**: Pretrained BERT model for Bengali (sagorsarker/bangla-bert-base) with 110 million parameters
- **Bengali-SBERT**: Sentence-BERT specifically trained on Bengali NLI data (l3cube-pune/bengali-sentence-bert-nli)

**Large Language Models:**
- **Sarvam-1**: A 2-billion parameter model specifically optimized for 10 Indic languages including Bengali, developed by Sarvam AI
- **Llama 3.2**: Meta's multilingual model with 1B and 3B variants supporting Bengali among other languages
- **TinyLlama-Bangla**: Fine-tuned TinyLlama for Bangla language tasks

### 5.3 Related Work in Fact-Checking

| Project | Approach | Language | Limitations |
|---------|----------|----------|-------------|
| Google Fact Check API | Cloud-based ML | English-focused | Limited Bangla support |
| ClaimBuster | Semantic matching | English | No Bangla support |
| Factmata | NLP analysis | Multi-language | Commercial pricing |
| This Project | RAG + Local LLM | Bangla | Requires local compute |

### 5.4 Gap Analysis

Existing solutions fail Bangla-speaking users due to multiple factors:

1. **Language Support Gap**: Most production fact-checking systems lack Bangla-trained models
2. **Cost Barriers**: Cloud APIs require ongoing payments that limit accessibility
3. **Privacy Issues**: Third-party processing exposes sensitive user data
4. **No Open-Source Alternatives**: Few community-driven solutions exist for Bengali

This project bridges these gaps by combining language-agnostic embeddings, local LLM inference, and specialized Bangla RSS feed integration.

---

## 6. Methodology

### 6.1 System Architecture

The platform follows a microservices architecture with three independent services:

| Component | Technology Stack | Port |
|-----------|----------------|------|
| News Gathering API | FastAPI + ChromaDB + LaBSE | 8000 |
| Fact Checker API | FastAPI + Ollama/HuggingFace | 8001 |
| Web Frontend | SvelteKit + TailwindCSS + Bun | 5173 |

### 6.2 News Collection Pipeline

The news gathering system operates through a six-stage pipeline:

1. **RSS Feed Monitoring**: The system monitors multiple Bangla news RSS feeds at configurable intervals (default: 300 seconds / 5 minutes)

2. **Article Fetching**: Each new article is fetched using curl_cffi with Chrome browser impersonation to avoid blocking

3. **Text Extraction**: BeautifulSoup extracts main content by removing navigation, scripts, styling, header, footer, and other non-content elements

4. **Embedding Generation**: LaBSE (Language-Agnostic BERT Sentence Embedding) generates 768-dimensional vectors for each article

5. **Vector Storage**: ChromaDB persists embeddings with metadata (title, link, publication date) for semantic similarity search

6. **API Exposure**: REST endpoints provide search functionality to downstream services

### 6.3 Data Filtering and Preprocessing in News Collection

The effectiveness of any retrieval-augmented generation system fundamentally depends on the quality of data stored in its knowledge base. In the context of Bangla news aggregation for fact-checking, raw data obtained from RSS feeds and web scraping contains numerous elements that would negatively impact downstream processing if not properly filtered and cleaned. This section details the comprehensive data filtering and preprocessing pipeline implemented in the News Gathering API, which ensures that only high-quality, relevant content enters the vector database while maintaining computational efficiency and storage optimization.

The first stage of data filtering occurs at the RSS feed entry level, where each article retrieved from monitored news sources undergoes initial validation before any network-intensive operations are performed. When the system discovers a new entry in an RSS feed, it extracts the fundamental metadata fields including the article URL, title, publication date, and unique identifier. The validation logic checks whether all essential fields are present and non-empty, as malformed or incomplete RSS entries cannot be processed meaningfully and would waste computational resources if accepted into the pipeline. Additionally, the system generates a document identifier based on the article URL or GUID, which serves as the primary key for duplicate detection and storage management. Any entry missing critical information such as a valid link or title is logged with an appropriate warning message and skipped from further processing, ensuring that only complete entries proceed to the fetching stage.

Duplicate detection represents a critical filtering mechanism that prevents the vector database from accumulating redundant articles while also protecting against duplicate embeddings that would skew semantic search results. Before attempting to fetch an article's full content, the system queries the ChromaDB collection using the document identifier to determine whether the article has already been indexed. If an existing entry is found, the processing pipeline immediately terminates for that particular article, avoiding unnecessary network requests and duplicate storage operations. This deduplication strategy operates at the URL level, which effectively handles scenarios where the same article might appear in multiple RSS feeds or where feed publishers might republish content with modified URLs. The persistence of this deduplication state across application restarts ensures that the system maintains its knowledge base integrity over time without manual intervention.

The article content fetching stage employs sophisticated web scraping techniques designed to extract pure textual content while eliminating the numerous noise elements that characterize modern news websites. The fetching mechanism uses curl_cffi with Chrome browser impersonation, which allows the system to retrieve web content while mimicking legitimate browser behavior and thereby avoiding anti-bot protections that many news websites implement. Upon receiving the HTTP response, the system passes the HTML content to BeautifulSoup for parsing and content extraction. The filtering process begins by removing entire categories of irrelevant HTML elements including script tags containing JavaScript code, style blocks defining CSS styling, header sections typically containing navigation menus and logos, footer areas with copyright notices and secondary links, aside elements with sidebar content, form elements for user input, iframe embeddings for external content, and image tags that serve primarily decorative or illustrative purposes rather than textual information. This aggressive filtering dramatically reduces the complexity of the parsed document while preserving the core article content.

Following structural element removal, the system performs text extraction from the cleaned HTML structure by first locating the body element and then identifying all paragraph elements within it. The extraction logic prefers paragraph-based content when available, as news articles typically organize their main content as sequential paragraphs, which naturally represents the most meaningful textual information. In cases where no paragraph elements are found, the system falls back to extracting all text content from the body element, ensuring that some textual representation is always obtained even from non-standard page layouts. The extracted text undergoes additional cleaning operations including the removal of excessive whitespace through normalization, where multiple consecutive spaces, tabs, and newline characters are consolidated into single spaces. This normalization ensures consistent text representation and prevents downstream embedding generation from being affected by formatting artifacts that do not carry semantic meaning.

The final filtering stage occurs during the vector storage preparation, where the extracted article content is combined with its title to create a unified document representation. The combined text follows a standardized format with the title appearing first, followed by a separator and then the full article body, which ensures that search queries can match against either the headline or the article content. The ChromaDB collection stores not only the combined document text but also structured metadata including the original article title, source URL, and publication date. This metadata serves dual purposes: it enables display of relevant information to end users when presenting search results, and it provides debugging capabilities for system operators who need to trace back retrieved content to its original source. The embedding function configured for the collection uses LaBSE (Language-Agnostic BERT Sentence Embedding) to generate 768-dimensional vector representations that enable semantic similarity search across the entire collection.

Search result filtering represents another important aspect of the data pipeline that occurs during query execution rather than during data ingestion. When downstream services such as the Fact Checker API submit semantic search queries, the News Gathering API retrieves the top-K most similar documents from ChromaDB based on cosine similarity between the query embedding and stored document embeddings. The system formats each search result to include the document's unique identifier, title, source URL, publication date, similarity distance metric, and a content snippet. The content snippet is generated by extracting the first 2000 characters of the stored document, which provides sufficient context for the language model to generate accurate fact-checking verdicts while keeping response sizes manageable. This 2000-character limit represents a carefully chosen balance between providing adequate contextual information and maintaining reasonable API response times and bandwidth usage. Results are sorted by relevance distance in ascending order, ensuring that the most semantically similar articles appear first in the result set.

The fact-checking process follows the RAG pattern:

1. User submits a claim via text, image URL, or article URL
2. Query embedding is generated using LaBSE
3. ChromaDB performs semantic search to retrieve top-K similar articles
4. LLM generates verdict using the retrieved context
5. Response includes verdict, explanation, and supporting articles

### 6.4 LLM Integration Strategy

The platform supports dual LLM backends:

**Ollama (Local):**
- Configuration: `OLLAMA_MODEL` environment variable
- Models tested: qwen2.5:1.5b, llama3.2:1b, sarvam-1
- Advantages: Privacy-preserving, no API costs, offline capability

**HuggingFace (Cloud-Optional):**
- Configuration: `HF_MODEL_NAME` environment variable
- Models available: jawadmohmmad/tinyllama-bangla-test-model, and other Bangla-specific models
- Advantages: Access to specialized models, no local compute requirements

### 6.5 Technology Stack

**Backend:**
- Framework: FastAPI (Python 3.13+)
- Database: ChromaDB (vector store)
- Embeddings: sentence-transformers/LaBSE
- LLM Runtime: Ollama / HuggingFace Transformers
- Package Management: uv

**Frontend:**
- Framework: SvelteKit 2.x
- Styling: TailwindCSS 4.x + DaisyUI
- Runtime: Bun
- HTTP Client: Axios

---

## 7. Results

### 7.1 System Implementation

The platform has been successfully implemented with three functional components:

**News Gathering API:**
- Collects articles from 4 Bangla news sources:
  - Jagonews24
  - Kaler Kantho
  - Prothom Alo (with additional feeds)
- Stores articles in ChromaDB with LaBSE embeddings
- Provides semantic search with configurable result counts (default: 5)
- Increased document snippet size from 500 to 2000 characters for better context

**Fact Checker API:**
- Accepts three input types: text, image URLs, and article URLs
- Retrieves contextually similar articles from the knowledge base
- Generates verdicts using local LLM via Ollama
- Returns structured responses with verdict types:
  - Supported
  - Contradicted
  - Insufficient Information
  - Mixed/Complex
  - Unknown

**Web Interface:**
- Clean, responsive UI built with SvelteKit + DaisyUI
- Tabbed interface for different input types
- Visual verdict indicators with color-coded alerts
- Article cards displaying title, similarity score, snippet, and source link

### 7.2 Verdict Classification System

The system now includes fuzzy matching to handle variations in LLM responses:

| LLM Output | Mapped Verdict |
|------------|----------------|
| "unsupported", "appears unsupported" | Supported |
| "contradicted", "false", "wrong" | Contradicted |
| "insufficient", "not enough", "limited" | Insufficient Information |
| "mixed", "complex", "partial" | Mixed/Complex |
| Other variations | Unknown |

### 7.3 Test Results

**Test Case 1: True Scientific Claim**
```
Input: "The earth is round and orbits the sun"
Verdict: Supported
Articles Retrieved: 5 Bangla news articles about solar system
```

**Test Case 2: False Claim**
```
Input: "The earth is flat and governments are hiding the truth"
Verdict: Insufficient Information
Explanation: No articles discuss flat earth theory
```

**Test Case 3: Bangla Claim**
```
Input: "দেশে আজ সোনা বিরিয়ানি খাওয়া নিষিদ্ধ করা হয়েছে"
Verdict: Insufficient Information
```

### 7.4 Model Comparison

| Model | Size | Bengali Support | Inference Speed |
|-------|------|-----------------|-----------------|
| qwen2.5:1.5b | 986MB | Limited | Fast |
| llama3.2:1b | 1.3GB | Good | Fast |
| sarvam-1 | 1.5GB | Excellent (Indic) | Moderate |
| HuggingFace Models | Variable | Specialized | Depends on hardware |

---

## 8. Discussion

### 8.1 System Performance

The implemented system demonstrates several key achievements:

1. **Automated Collection**: The news gathering pipeline successfully collects and indexes Bangla articles without manual intervention, with configurable fetch intervals

2. **Semantic Search**: LaBSE embeddings provide effective cross-language semantic matching, enabling the system to find relevant articles even when query language differs from stored content

3. **Flexible LLM Support**: The dual-backend architecture allows seamless switching between Ollama and HuggingFace models, facilitating research and comparison

4. **Improved Context**: Increasing snippet size from 500 to 2000 characters significantly improved the LLM's ability to generate accurate verdicts

### 8.2 Challenges Encountered

1. **Initial API Quota Limits**: The free-tier Gemini API quota (5 requests) was quickly exhausted during testing, necessitating the switch to local LLM solutions

2. **Bengali Semantic Understanding**: Initial testing with qwen2.5:1.5b showed limited Bengali comprehension, leading to mismatched verdicts

3. **Verdict Parsing Issues**: The LLM returned variations like "unsupported" instead of exact enum values, causing all verdicts to default to "Unknown"

4. **Image Processing Limitations**: Ollama vision model support is limited, requiring disabling of image fact-checking feature

### 8.3 Solutions Implemented

1. **Switched to Ollama**: Provided unlimited local inference without API costs
2. **Improved Prompt Engineering**: Modified verdict extraction prompts to ask for uppercase single-word responses
3. **Added Fuzzy Matching**: Implemented keyword-based verdict classification to handle LLM response variations
4. **Created Management Scripts**: Developed justfiles for easy service management

### 8.4 Limitations

1. **Embedding Model**: LaBSE is language-agnostic rather than Bangla-specific, potentially missing nuanced semantic relationships
2. **LLM Quality**: Current Ollama models (1-3B parameters) have limited Bengali language capabilities compared to larger or specialized models
3. **News Sources**: System depends on RSS feeds; articles not in feed format cannot be collected
4. **No Image Support**: Image fact-checking remains disabled due to Ollama vision limitations

---

## 9. Future Work

### 9.1 Short-Term Improvements

1. **Bangla Embedding Models**: Integrate specialized Bangla embedding models (BanglaBERT, Bengali-SBERT) for improved semantic matching

2. **Vision Capabilities**: Implement image fact-checking using vision-capable LLMs (llava:7b or similar)

3. **Additional News Sources**: Expand RSS feed collection to include more Bangla news outlets

4. **Model Comparison Framework**: Create systematic benchmarking to compare different LLM performance on Bangla fact-checking

### 9.2 Long-Term Enhancements

1. **Cross-Lingual Verification**: Add support for English-to-Bangla and Bangla-to-English cross-lingual fact-checking

2. **Real-Time Verification**: Implement live claim tracking as news breaks

3. **Multi-Modal Verification**: Expand to support video and audio content verification

4. **Distributed Deployment**: Containerize services using Docker for easier deployment and scaling

5. **Community Contributions**: Create mechanisms for users to submit additional news sources and verify claims

---

## 10. Conclusion

This capstone project demonstrates the feasibility of building a localized, privacy-preserving fact-checking platform for Bangla language content. By combining Retrieval-Augmented Generation architecture with local large language model inference, the system addresses critical limitations of existing cloud-based solutions.

The key contributions of this project include:

1. **Automated Bangla News Collection**: A robust pipeline that monitors multiple Bangla RSS feeds, fetches full article content, and indexes them in a vector database for semantic search

2. **Semantic Search Capability**: Implementation of language-agnostic embeddings (LaBSE) that effectively match user claims against stored Bangla news articles

3. **Flexible LLM Backend**: A dual-provider architecture supporting both Ollama (local) and HuggingFace (cloud-optional) models, enabling researchers to compare different approaches

4. **User-Friendly Interface**: A responsive web application that allows users to submit claims via text, images, or article URLs and receive detailed fact-checking results

5. **Improved Context Handling**: Optimization of article snippet size from 500 to 2000 characters for better LLM understanding

The system successfully handles various fact-checking scenarios, providing verdicts of "Supported," "Contradicted," or "Insufficient Information" based on retrieved context. While current models show limitations in Bengali language understanding, the flexible architecture allows for easy integration of improved models as they become available.

This project serves as a foundation for future research in Bangla NLP and fact-checking, demonstrating that effective, privacy-preserving solutions are achievable with open-source tools and consumer-grade hardware.

---

## References

1. Lewis, P., Perez, E., Piktus, A., Petroni, F., Karpukhin, V., Goyal, N., ... & Kiela, D. (2020). Retrieval-augmented generation for knowledge-intensive NLP tasks. *Advances in Neural Information Processing Systems*, 33, 9459-9474.

2. Google. (2020). Language-agnostic BERT Sentence Embedding (LaBSE). *Google Research*. https://github.com/google-research/LaBSE

3. Sagor, M. O. (2021). BanglaBERT: Pretrained language model for Bengali. *GitHub Repository*. https://github.com/sagorsker/bangla-bert

4. L3Cube Pune. (2023). Bengali-SBERT: Sentence-BERT for Bengali. *Hugging Face Model Hub*. https://huggingface.co/l3cube-pune/bengali-sentence-bert-nli

5. Sarvam AI. (2025). Sarvam-1: Indic Language Model. *Ollama Model Registry*. https://ollama.com/mashriram/sarvam-1

6. Meta. (2024). Llama 3.2: Multilingual large language models. *Meta AI Blog*. https://ai.meta.com/blog/llama-3-2/

7. Ollama. (2024). Run large language models locally. *Ollama Documentation*. https://github.com/ollama/ollama

8. Chroma. (2024). ChromaDB: AI-native embedding database. *Chroma Documentation*. https://docs.trychroma.com/

9. FastAPI. (2024). FastAPI framework for building APIs with Python. *FastAPI Documentation*. https://fastapi.tiangolo.com/

10. SvelteKit. (2024). SvelteKit web framework. *SvelteKit Documentation*. https://kit.svelte.dev/

11. Kabir, M. R., Rahman Nabil, M. M., & Khan, M. A. (2024). BanglaEmbed: Efficient Sentence Embedding Models for a Low-Resource Language. *arXiv preprint arXiv:2411.15270*.

12. Raihan, N., & Zampieri, M. (2025). TigerLLM - A Family of Bangla Large Language Models. *ACL 2025*.
