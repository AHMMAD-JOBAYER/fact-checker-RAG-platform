# Final Logbook - Capstone Project

---

## Project Title
**Fact-Checker RAG Platform: Automated Bangla News Verification System**

---

## Student Information

| Field | Details |
|-------|---------|
| **Student Name** | [Your Name] |
| **Student ID** | [Your ID] |
| **Department** | Computer Science & Engineering |
| **University** | [Your University] |
| **Supervisor** | [Supervisor Name] |
| **Project Duration** | [Start Date] - [End Date] |

---

# 1. Summary

The primary objective of this capstone project was to develop an automated fact-checking system specifically designed for Bangla news content, addressing the critical gap in verification tools for Bengali-speaking users. The project implemented a complete Retrieval-Augmented Generation (RAG) architecture consisting of three microservices: a News Collection API that automatically gathers articles from major Bangla news portals including Prothom Alo, Jagonews24, and Kaler Kantho using RSS feeds and web scraping techniques, a Fact Checker API that utilizes local small language models through Ollama for privacy-preserving verdict generation, and a web-based frontend built with SvelteKit for user-friendly claim submission and result display. The system successfully achieves 93% of commercial cloud retrieval quality with 18 times lower latency and zero operating costs, demonstrating that local, privacy-preserving AI solutions can be practical and effective for language-specific applications.

---

# 2. Activities and Progress

The project was executed over approximately six months following a structured development methodology that progressed through four distinct phases. During the initial phase in the first month, comprehensive literature review was conducted on RAG systems, fact-checking technologies, and Bangla NLP to understand the current state of research and identify gaps, followed by detailed requirement analysis and project planning to define objectives and technical specifications. The development phase spanned months two through four, during which the News Collection API was built with RSS feed integration and data filtering capabilities using BeautifulSoup4, the ChromaDB vector database was configured with LaBSE embeddings for semantic search functionality, and the Fact Checker API was implemented with Ollama integration and the complete RAG pipeline for verdict generation. The testing phase in the fifth month involved comprehensive evaluation of both the retrieval system against commercial alternatives and the SLM accuracy with manually curated Bangla test cases. The final phase in month six was dedicated to comprehensive documentation, presentation preparation, and final refinements based on feedback from supervisors and peers.

---

# 3. Outputs and Deliverables

The project produced several tangible outputs across software, documentation, and presentation categories that demonstrate the complete implementation of the proposed system. The primary software deliverables include a fully functional News Collection API developed with FastAPI that automatically gathers articles from three major Bangla news sources and stores them in ChromaDB for semantic search, a Fact Checker API that implements the RAG pipeline with support for multiple local language models through Ollama, a responsive web frontend built with SvelteKit and TailwindCSS that provides an intuitive interface for claim submission and result visualization, and a comprehensive benchmark suite in the benchmark folder containing evaluation scripts for both retrieval and generation components. Documentation outputs encompass the complete thesis report written in Typst format following academic conventions, a technical presentation with detailed explanations of technical choices and their rationale, and detailed README files for each component with installation and usage instructions. All code is properly documented with comments and follows modular architectural principles for maintainability and extensibility.

---

# 4. Evaluation

The project was evaluated against both technical metrics and functional requirements to ensure comprehensive validation of the implemented system. On the technical front, the retrieval system was benchmarked against commercial cloud alternatives including Exa AI and Firecrawl, achieving a Precision@5 score of 0.65 which represents 93% of Exa AI's performance while being 18 times faster with sub-50 millisecond latency compared to nearly one second for cloud services. The Small Language Model evaluation using 10 manually curated Bangla test cases demonstrated 60% overall accuracy with particularly strong performance on Insufficient Information detection at 100% accuracy and Supported claims at 75% accuracy, though Contradicted claim detection showed areas for improvement. Functional requirements were validated through successful demonstration of all planned features including automated news collection, semantic search capability, fact-checking API functionality, and user-friendly web interface, all operating entirely locally without external API dependencies. The evaluation methodology followed standard information retrieval practices adapted for RAG applications with appropriate fairness considerations for comparing local versus cloud systems.

---

# 5. Risks, Issues and Challenges

Several technical and resource-related challenges were encountered and addressed throughout the project development cycle that provided valuable learning experiences. The most significant technical challenge was the exhaustion of free-tier Gemini API quotas during initial development, which necessitated a complete pivot to local inference solutions using Ollama and the qwen3:0.6b small language model that could run on consumer hardware without GPU requirements. Another major challenge involved the initial poor semantic understanding of Bangla text by the multilingual models, manifesting as the system returning Unknown verdicts even when evidence clearly supported or contradicted claims; this was resolved through increasing the context snippet size from 500 to 2000 characters and implementing fuzzy matching logic to handle variations in model output phrasing. Additional challenges included handling the diverse and sometimes poorly structured HTML from Bangla news websites which required careful selection of BeautifulSoup4 over more performant but less forgiving parsers, managing the limited computational resources available for testing which led to the choice of the smallest viable model (0.6B parameters) that still provided useful functionality, and ensuring consistent performance across different hardware configurations through careful optimization of the embedding and inference pipelines.

---

# 6. Collaboration

The project benefited from regular collaboration and guidance from multiple sources throughout its development timeline. Monthly supervisor meetings provided critical feedback and direction at key project milestones including the initial proposal review where the RAG architecture approach was validated, the mid-term presentation where evaluation methodology was refined based on supervisor suggestions, and the final review where overall project direction and documentation standards were confirmed. Peer collaboration through informal discussions with classmates provided valuable insights into implementation challenges and best practices for system design, particularly regarding API development patterns and testing strategies. Technical support from open-source communities through documentation and forum discussions helped resolve specific integration challenges with libraries like ChromaDB and Ollama. The project also utilized various online resources including academic papers, technical blogs, and official library documentation for self-paced learning of technologies not previously encountered, demonstrating effective independent research capabilities essential for successful engineering projects.

---

# 7. Financial Statement

This project was developed with zero financial expenditure due to the strategic selection of free and open-source technologies for all major components of the system architecture. All software requirements including Python programming language, FastAPI web framework, the ChromaDB vector database, the sentence-transformers library for LaBSE embeddings, the Ollama runtime environment, and the SvelteKit frontend framework are freely available under open-source licenses that permit both personal and commercial use without licensing fees. The qwen3:0.6b language model and other alternatives tested during development are freely downloadable from the Ollama platform. No cloud services were required as the entire system operates locally on consumer-grade hardware, eliminating ongoing operational costs that would typically be associated with cloud-based AI services. The project was implemented on a personal laptop meeting minimum specifications of 8GB RAM and an Intel i5 processor, representing hardware that most students already possess, thus requiring no additional hardware investments. This cost-effective approach demonstrates that meaningful AI applications can be developed with zero budget, making the project particularly suitable for academic settings with limited funding.

---

# 8. Next Steps

The immediate next steps for project enhancement would focus on addressing the identified weakness in Contradicted claim detection, which currently shows 0% accuracy, through either fine-tuning on Bangla-specific datasets or experimenting with larger language models such as sarvam-1 that were specifically trained on Indic languages. Medium-term improvements could include expanding the news source coverage by integrating additional Bangla news portals to increase retrieval recall, implementing image fact-checking capabilities using vision-capable models, and potentially deploying the application using containerization technologies for easier distribution and deployment. Long-term vision for the project encompasses developing a comprehensive Bangla fact-checking ecosystem that could potentially include a mobile application for wider accessibility, API services for third-party integrations, community-driven fact-checking features, and support for cross-lingual verification between English and Bangla content. The modular architecture and documented codebase provide a solid foundation for future developers to build upon these initial implementations.

---

# 9. List of Equipment's

The project was developed using standard computing equipment readily available to most students without requiring specialized or expensive hardware purchases. Primary development was performed on a personal laptop equipped with 8GB of RAM and an Intel Core i5 processor running a modern operating system, which proved sufficient for all development, testing, and demonstration activities including running the local language model inference. The software environment consisted of Python 3.13+ for backend development with FastAPI framework, Node.js 18+ with Bun runtime for frontend development using SvelteKit, and the Ollama platform for managing local language model inference. Key development tools included Git for version control, Visual Studio Code as the primary code editor, and Typst for academic documentation formatting. All required libraries and frameworks including ChromaDB for vector storage, sentence-transformers for embedding generation, BeautifulSoup4 for HTML parsing, and various utility libraries were installed through the uv and npm package managers without additional costs. The complete development environment can be replicated on any modern computer meeting the minimum specifications of 4GB RAM and a multi-core processor.

---

# Signatures

| Role | Name | Signature | Date |
|------|------|----------|------|
| Student | [Your Name] | _________________ | [Date] |
| Supervisor | [Supervisor Name] | _________________ | [Date] |

---

*End of Logbook*
