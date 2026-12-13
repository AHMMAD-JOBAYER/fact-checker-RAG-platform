#import "@preview/gallus-hsg:1.0.1": *
#import "@preview/fletcher:0.5.8": *

= Methodology
#figure(
  image("../figures/step1_diagram.jpg"),
  caption: "A brief system architecture",
) <step1>

The system gathers news stories of Bangla news sites. Articles are automatically retrieved using online news portal, and filtered to eliminate unwanted information, and ready to be stored in the system.Any articles gathered are placed in a database, which is searchable. The database organizes normalizes the articles in the sense that once a user posts a claim, the system will be able to locate the most relevant articles with a quick response. news items to that effect.Claims are analyzed by the system using artificial intelligence. of stored news articles. The AI analyzes the statement and locates similar articles in the. database, and then finds out whether the claim is true, false or unverifiable according to the. available evidence.The system has a web interface where users interface with the system. Users can submit they claim in its various forms and get detailed outcomes of the claim being true or false. backed up by evidence, refuted by evidence, or in case there is not sufficient information to make a determination.

== News Collection pipeline

#figure(
  image("../figures/step2_diagram.jpg"),
  caption: [News Collection Architecture],
)<step2>

news collection pipeline the news information is collected and processed to be further used. The process starts with a collection of several news portals, whereby their RSS is used to gather content. feeds. These feeds give out updates in an orderly manner of the articles published recently. The collected data then through a data filtering phase, where redundant, unnecessary or noisy data are filtered. is filtered off and only useful news information is retained. The purified text is after filtering. transformed into embeddings, or numerical, vector representations that encode the. meaning of the news articles. Lastly, such embeddings are put in a vector. database, which supports an efficient semantic search, retrieval, and downstream applications of AI, such as. as recommendation systems, summarization or question answering.

=== News Portals

news portal is a website or digital platform that publishes and distributes news content from various sources on the internet. In Bangladesh, many newspaper have their own web portal. Some news portals are tottally web based, they dont have any paper versions. Some most popular web portals in Bangladesh are:

- Prothom Alo
- Bangla News 24
- Bangla Tribune
- Jagonews24
- Kaler Kontho

#grid(
  columns: (1fr, 1fr),
  rows: (auto, auto),
  figure(image("../figures/banglanews24.png"), caption: [Bangla News 24]),
  figure(image("../figures/jagonews24.png"), caption: [Jago News 24]),

  figure(image("../figures/kaler_kontho.png"), caption: [Kaler kontho]),
  figure(image("../figures/prothom_alo.png"), caption: [Prothom Alo]),
)

=== Really Simple Syndication (RSS) Feeds

An RSS feed is a way for websites—especially news portals, blogs, and podcasts—to publish updates automatically so readers can see new content in one place without visiting each site. It is a standardized XML-based format that lists the latest content from a website. A RSS Feed normally contains-

#figure(
  caption: [Rss Feed Components],
  table(
    columns: 1,
    inset: 8pt,

    [*RSS Feed Contents*],

    [Title of the news article],

    [Short description or summary of the article],

    [Date and time when the article was published],

    [Direct link to the main article page],

    [Featured image related to the article],

    [Complete article content *(optional)*],
  ),
)

#figure(
  block(
    fill: luma(240),
    inset: 10pt,
    radius: 4pt,
    stroke: 1pt + gray,
    ```xml
    <?xml version="1.0" encoding="utf-8" ?>
          <rss version="2.0"
          xml:base="https://www.jagonews24.com/"
          xmlns:atom="http://www.w3.org/2005/Atom"
          xmlns:dc="http://purl.org/dc/elements/1.1/"
          xmlns:media="http://search.yahoo.com/mrss/"
          xmlns:content="http://purl.org/rss/1.0/modules/content/">
          <channel>
              <title>jagonews24.com | rss Feed</title>
              <link>https://www.jagonews24.com/rss/</link>
              <description>A RSS news feed containing Jago News articles.</description>
              <dc:language>bn-bd</dc:language>
              <dc:creator>Jago News (info@jagonews24.com)</dc:creator>
    	<dc:rights>Copyright 2026 jagonews24.com</dc:rights>
    	<dc:date>2026-03-06T05:19:29+06:00</dc:date>
              <item>
                  <title>চট্টগ্রামে ছিনতাইকারী চক্রের দুই সদস্য আটক</title>
                  <link>https://www.jagonews24.com/national/news/1099602</link>
                  <description>চট্টগ্রাম নগরের পাঁচলাইশে ...</description>
                  <pubDate>Fri, 06 Mar 2026 17:03:36 +0600</pubDate>
                  <media:content medium="image" width="750" height="390" url="https://..jpg"/>
                  <content:encoded><![CDATA[<p>চট্টগ্রাম নগরের পাঁচলাইশে ...</p>]]></content:encoded>
              </item>

    ```,
  ),
  caption: [RSS feed in xml format],
)

Most popular webportals (like BBC) include full text. Bangladesh news portals dont include full content in rss feed. Also most of them dont have RSS feed implemented. The available newsportal with RSS feed in Bangladesh are-




#figure(
  caption: [Bangla News Portal with RSS Feeds],
  table(
    columns: (1fr, 1fr),
    [], [],
    [Prothom Alo], [Daily Star],
    [bdnews24], [Dhaka Post],
    [Banglanews24], [Bangla Tribune],
    [Jugantor], [Kaler Kantho],
    [Risingbd],
  ),
)

From these RSS feeds, three were selected for their *availability and reliability*

#figure(
  caption: [Selected RSS Feeds],
  table(
    [],
    [Prothom Alo],
    [Jagonews24],
    [Kaler Kantho],
  ),
)

News articles are not collected directly from RSS feeds because many news portals do not provide the complete article content within the feed. For tha reason, the RSS feed typically contains only a breif descriptip of the main article.

To obtain the complete content, the implemented strategy involves following the article link provided in the RSS feed and retrieving the full text from the official webpage of the news portal.

The raw content extracted from these webpages is most of the time unstructured and contains various forms of unnecessary data, such as HTML tags, advertisements, navigation elements, and other unnecessary components. So, a data filtering process is needed to clean and structure the extracted content before it can be used for further analysis or processing.
=== Data Filering

#figure(
  image("../figures/data_filtering_step2.jpg"),
  caption: [Data Filtering],
)<data_filtering>

When news articles are collected directly from a news portal’s webpage, the extracted content is often unstructured and unsuitable for immediate use in Artificial Intelligence (AI) systems. Webpages are designed mainly for making it easy for humans to read by adding visual decoration. For that reason, the HTML content of a news article page mostly contains many non-content elements such as navigation menus, advertisements, social media widgets, related article sections, comment blocks, and embedded scripts. When the web page is downloaded in raw html format, these html tag and there contents are included along with the actual article text. This are messy and inconsistent data for AI, which can badly affect AI tasks such as summarization, classification, or information retrieval.

For Retrieval-Augmented Generation (RAG) systems, it is important to only include the main news article only. Raw webpage data always include unnecessary  markup, duplicated text, or irrelevant sections that provide no value for the Language model. If this data is passed directly into an AI, it can reduce model performance as those unnecessary contents are added for the AI and it takes them as context, which is not true. For that reason, a preprocessing stage is required to extract only the meaningful sections of the article, such as the headline, publication date, author information, and the primary body text.

#figure(
  image("../figures/necessary_news_data.png"),
  caption: [necessary new data],
)<necessary_new_data>

#figure(
  image("../figures/unnecessary_news_data.png"),
  caption: [unnecessary new data],
)<unnecessary_new_data>

BeautifulSoup4, a Python library that is used to process HTML, is used in this data cleaning pipeleine. and XML documents, was used for that cleaning purpose. BeautifulSoup selectively extract relevant elements. In this project Beautifulsoup will be able to recognize certain HTML tags or CSS. corresponding classes to the article body (e.g., \<article\> or \<div class=content\> or tags). With these selectors, Beautifulsoup can eliminate undesirable elements like, ,, With the aid of these selectors, Beautifulsoup is able to eliminate unwanted elements, including, and. advertisement containers. In addition, BeautifulSoup can be employed to filter out HTML tags and extract. only the text content. Under this process, the webpage information is converted to a complex. HTML document to clean and structured text format that can be retrieved using a retrieval system.

#figure(
  caption: "HTML Parsing Libraries Comparison",
  table(
    columns: (1fr, auto, auto, auto),
    [*Library*], [*Ease of Use*], [*Speed*], [*Selection Reason*],
    [BeautifulSoup4], [Easy], [Slow], [#text(weight: "bold")[Selected]],
    [Scrapy], [Medium], [Fast], [Overkill for simple tasks],
    [lxml], [Hard], [Very Fast], [Less forgiving for errors],
  ),
) <tbl-html-parsers>

A comparison of HTML parsing libraries is in @tbl-html-parsers. BeautifulSoup4 was chosen due to the reason of. it offers the most novice friendly API that has automatic encoding detection, splendid error. support of deformed HTML, and transparent interoperability with Python request packages.



=== Embeddings

Generation-retrieval This is an essential element in any retrieval-augmented generation. system, converting raw textual content into dense numerical representation of vectors that are. capture semantic meaning. LaBSE is used to power the embedding generation in this project. A state-of-the-art model, (Language-Agnostic BERT Sentence Embedding), was created by. Google Research which generates 768-dimensional vectors of input text. Table 6 overviews the main specifications of the embedding model employed in this project.

#figure(
  caption: "Embedding Model Specifications",
  table(
    columns: (1fr, 1fr),
    [*Specification*], [*Value*],
    [Model Name], [sentence-transformers/LaBSE],
    [Vector Dimensions], [768],
    [Developer], [Google Research],
    [Languages Supported], [109 including Bengali],
    [Library], [sentence-transformers],
    [Default Device], [Auto (CUDA if available)],
  ),
) <tbl-embedding-specs>

The reason why LaBSE was selected to be used in this project is the language-agnostic characteristic that it has. allows it to read and write both Bangla and English text without the need to use language- specific fine-tuning. Sentence-transformers library is used to implement the model. offers a simple interface to load pre-trained models and get embeddings. efficiently. When embedding is being started, it will automatically determine whether a. CUDA-capable GPU is supported and takes the right device to compute with; otherwise, it will use CPU. there is no acceleration, and it smoothly deaccelerates to CPU processing, which makes the system. supported by a great variety of hardware setups such as consumer grade laptops. and desktop computers.

Embedding generation process starts with the text that is cleaned and preprocessed at the <|human|>Embedding generation process starts with the cleaned and preprocessed text at the. data filtering step, that amalgamates the article title and body text into a single string repre. sentation. Table 7 shows the entire pipeline of embedding raw text into vector storage.

#figure(
  caption: "Embedding Generation Pipeline",
  table(
    columns: (auto, 1fr, auto),
    [*Step*], [*Process*], [*Output*],
    [1. Input], [Title + Body Text], [Combined String],
    [2. Encode], [LaBSE Transformer], [PyTorch Tensor],
    [3. Convert], [Tensor to NumPy], [NumPy Array],
    [4. Format], [NumPy to List], [Python List],
    [5. Store], [ChromaDB Insert], [Vector in DB],
  ),
) <tbl-embedding-process>

This aggregated text is then fed into the LaBSE model that encodes the text to a 768-dimensional space. dense vector-based on bidirectional transformer architecture. The sentence-transformers library by default, embeddings are returned as a PyTorch tensor, and converted to a NumPy. array to be efficiently stored and computed. Lastly, the NumPy array is translated to a Python. list format compatible with the requirements of ChromaDB in terms of storage embedding. This entire pipeline makes sure that every news article in collection is represented as a semantic. vector which can be mathematically compared with other vectors based on similarity measures such as. as cosine distance. The beauty with using LaBSE embeddings is that they capture deep. semantic relationships among texts, i.e. articles on similar topics will have. embeddings which are mathematically similar in the high-dimensional vector space, though they may be. are written in other languages or use other vocabulary.

=== Vector Database

The persistent storage layer, which contains all embedded news is the vector database. articles and allows quick similarity search operations. This project uses the ChromaDB, an open- source embedding database created with AI-specific applications, which offers a straightforward. but strong interface to store, read and query vector embeddings and associated metadata. @tbl-chromadb-config sums up the ChromaDB setup that was employed in this project.

#figure(
  caption: "ChromaDB Configuration",
  table(
    columns: (1fr, 1fr),
    [*Parameter*], [*Value*],
    [Client Type], [PersistentClient],
    [Storage], [Local Disk],
    [Default Collection], [news_articles],
    [Environment Variable], [CHROMADB_PATH],
    [Collection Variable], [COLLECTION_NAME],
  ),
) <tbl-chromadb-config>

ChromaDB has a PersistentClient, which keeps all the data on the disk. instead of memory, it is necessary to make sure that the body of knowledge accumulated is carried over. application restarts and system reboots. The place of storage can be defined by the CHROMADB_PATH environment variable that enables flexibility to deploy it in various ways. path structures and storage places. Articles are classified into in ChromaDB. named collections, with this project using a default collection named “news_articles” that can be configured with the COLLECTION_NAME environment variable as necessary.

The schema of the document that is to be used to store each news article in the vector is described in @tbl-document-schema database.

#figure(
  caption: "Document Schema in ChromaDB Collection",
  table(
    columns: (auto, 1fr, 1fr),
    [*Field*], [*Type*], [*Description*],
    [id], [String], [Unique URL or GUID],
    [document], [String], [Title + Article Text],
    [metadata.title], [String], [Article Headline],
    [metadata.link], [String], [Source URL],
    [metadata.pubDate], [String], [Publication Date],
    [embedding], [List[float]], [768-dim LaBSE Vector],
  ),
) <tbl-document-schema>

Every document in the collection has a well-defined schema, which contains a distinct. document identifier based on the article URL or GUID, the full text of the document. joining title and body, formatted metadata with the original title, source URL and the date of publication, and the 768-dimensional embedding of the publication produced by the LaBSE.

The vector database facilitates various key operations that make available the fact-checking work. flow. @tbl-db-operations  summarizes the major database operations.

#figure(
  caption: "ChromaDB Operations",
  table(
    columns: (auto, 1fr, 1fr),
    [*Operation*], [*Purpose*], [*Use Case*],
    [add], [Insert new documents], [New article indexing],
    [query], [Semantic similarity search], [Finding relevant articles],
    [get], [Retrieve by ID], [Duplicate detection],
    [delete], [Remove documents], [Data management],
  ),
) <tbl-db-operations>

#figure(
  caption: "Vector Database Comparison",
  table(
    columns: (1fr, auto, auto, auto, auto),
    [*Database*], [*Type*], [*Setup*], [*Local Storage*], [*Selection*],
    [ChromaDB], [Vector DB], [Easy], [Yes], [#text(weight: "bold")[Selected]],
    [Pinecone], [Vector DB], [Medium], [No], [Requires cloud],
    [Weaviate], [Vector DB], [Hard], [Yes], [Complex setup],
    [FAISS], [Library], [Medium], [No], [No persistence],
  ),
) <tbl-vector-db>

@tbl-vector-db  includes the comparison of the options of the vector databases. ChromaDB was chosen as opposed to options due to its lightweight, Python-native implementation with PersistentClient to. local storage without having to use external services. It smoothly combines with sentence- transformers makes embedding pipeline simple, whereas other systems such as Pinecone need cloud. subscriptions and Weaviate require more intricate set up configurations.

The main task is semantic search in which query text is converted to an initially. embedding with the identical LaBSE model, followed by ChromaDB cosine similarity. calculations to find the K most similar documents from the collection. The similarity search not only replies the corresponding documents but also distance scores which show the similarity. and every result has the query, so downstream applications can filter or rank results based on the query. on relevance thresholds. Also, the database allows direct retrieval based on ID, which is. checked in the duplicate detection process to determine whether a certain article has already been checked. has been indexed prior to trying to fetch and process its contents. The combination of efficient ChromaDB is a perfect database because of its ability to use both a vector similarity search and a traditional database lookup operation. this RAG-based fact-checking system, which offers the quick retrieval features. required to check facts in real-time and still be able to use persistence required to build. a developing pool of proven news stories.

== Retrieval-Augmented Generation (RAG) Workflow

The main mechanism that facilitates this factchecking system to produce correct and contextually relevant verdicts is Retrieval-Augmented Generation (RAG). Unlike traditional RAG complements the generation process of the language models that are only trained by the use of the training data. by inference, by dynamically accessing appropriate information in an external knowledge base. time. The method is especially useful in fact-checking applications in which the model. needs up-to-date information that it might not have in its training data. The RAG In this system, workflow involves three consecutive steps which include retrieval of relevant documents. based on the vector database, context-enhancement of the claim made by the user, and production of a verdict on fact-checking by the language model. The entire RAG is shown as in @fig-rag-workflow. pipeline implemented in this project

#figure(
  image("../figures/step3_diagram.jpg"),
  caption: [RAG Workflow Pipeline],
) <fig-rag-workflow>
// #figure(
//   caption: "RAG Workflow Pipeline",
//   diagram(
//     cell-size: (30mm, 15mm),
//     {
//       node(shape: rect, fill: luma(230), stroke: 1pt)[User Claim]
//       edge("->")
//       node(shape: rect, fill: luma(230), stroke: 1pt)[LaBSE\nEmbedding]
//       edge("->")
//       node(shape: rect, fill: luma(230), stroke: 1pt)[ChromaDB\nVector Search]
//       edge("->")
//       node(shape: rect, fill: luma(230), stroke: 1pt)[Top-K\nArticles]
//       edge("->")
//       node(shape: rect, fill: luma(230), stroke: 1pt)[Prompt\nAugmentation]
//       edge("->")
//       node(shape: rect, fill: luma(230), stroke: 1pt)[SLM\nGeneration]
//       edge("->")
//       node(shape: rect, fill: luma(230), stroke: 1pt)[Verdict\n+ Explanation]
//     }
//   )
// ) <fig-rag-workflow>

=== Retrieval

The RAG pipeline is based on the retrieval stage which is in charge of identifying the most. relevant articles in the knowledge base according to the claim of the user. When a user submits a fact-checking claim, the system initially transforms the text of the claim into a 768-dimensional representation. embedding vector with same LaBSE model as used during indexing of the articles. This embedding is then compared to all stored article embeddings in ChromaDB using cosine. similarity calculations. The system retrieves the top-K similar articles, K being a. configurable parameter (default: 5). The entire process of retrieval as specified in @tbl-retrieval-steps is user. input to document retrieval.

#figure(
  caption: "Retrieval Pipeline Steps",
  table(
    columns: (auto, 1fr, auto),
    [*Step*], [*Process*], [*Output*],
    [1. Input], [User submits text claim], [Raw Claim String],
    [2. Embed], [LaBSE encodes claim], [768-dim Vector],
    [3. Search], [ChromaDB cosine similarity], [Ranked Results],
    [4. Filter], [Select Top-K articles], [K Relevant Articles],
    [5. Extract], [Get title, link, snippet], [Structured Data],
  ),
) <tbl-retrieval-steps>

The retrieval mechanism is made to be quick and effective and the normal latency is less than 50. milliseconds of knowledge base of some thousands of articles. The system returns not only the entire content of the article as well as metadata such as the title, source URL, date of publication and so on. a similarity score in which the articles are closely related to the query. This similarity score is crucial for the downstream generation stage, as it helps the language model weight the weight of various context articles in developing its verdict.

=== Augmentation

Augmentation stage converts the raw retrieved articles into a structured prompt that. that the language model is able to process. This step is important as it will determine the quality of the augmented prompt has a direct influence on the accuracy and relevance of produced verdict. The system constructs the augmented prompt by combining three main components: the original user claim, the retrieved context articles, formatted with their snippets and titles, and specific. instructions which direct the language model on how to analyse the claim. @tbl-prompt-structure shows the nitty-gritty design of the augmented prompt employed in this project.

#figure(
  caption: "Prompt Structure for Augmentation",
  table(
    columns: (auto, 1fr, 1fr),
    [*Component*], [*Content*], [*Purpose*],
    [Claim Section], [Original user claim], [Primary input to verify],
    [Context Header], ["Consider the following related news article snippets as context:"], [Instruction for model],
    [Article 1], [Title + Link + Snippet], [Evidence for verdict],
    [Article 2], [Title + Link + Snippet], [Evidence for verdict],
    [...], [...], [...],
    [Instructions], [Fact-checking guidelines], [Output format guidance],
  ),
) <tbl-prompt-structure>

The context articles are written in clear delimiters (— Context Article and — End Article. --) in order to enable the language model to identify various sources. Each article includes its source attribution title, the direct link to the source to verify and a 2000 character snippet. taken out of the body of the article. This is specifically instructed in the instruction section to the model. judgment ONLY based on the given context and to admit the lack of information. This methodical strategy makes sure that the language model is able to make good use of the retrieved. context and be open about the constraints of its knowledge.

#figure(
  caption: "Sample Prompt Augmentation (Pseudo-code)",
  block(
    fill: luma(240),
    inset: 10pt,
    radius: 4pt,
    stroke: 1pt + gray,
    ```txt
    FACT-CHECK REQUEST:
    Claim: "[User submitted claim]"

    CONTEXT ARTICLES:
    --- Article 1 ---
    Title: [Article Title]
    Link: [Source URL]
    Snippet: [First 2000 chars of article]...
    --- End Article 1 ---

    INSTRUCTIONS:
    - Analyze the claim based ONLY on the context provided
    - Provide verdict: SUPPORTED, CONTRADICTED, INSUFFICIENT INFORMATION, MIXED/COMPLEX
    - Include explanation citing specific articles
    ```,
  ),
)

The augmentation process also takes care of the situations in which no pertinent articles can be identified in the. knowledge base. In these cases the system will have a message that says No directly. the database contained related articles to provide context to the language model is conscious of. of the lack of supporting evidence and can appropriately adjust its verdict to “Insufficient Instead of unfounded assertions, Information.

=== Generation

The Small Language Model (SLM) handles the augmented in the generation stage. immediate to issue a fact-checking judgment and clarification. The model is given the full. augmented prompt and produces a response that consists of a verdict classification and a. detailed explanation. The generation process is to make uniform and vindicate verdicts. divided into two passes. The model develops a detailed explanation in the first pass that analyzes. the assertion of the given context. In the second pass, only one model is requested to extract. an answer that consists of a single word, based on a predefined set of options. This is a two-stage as shown in @tbl-generation-flow generation process.

#figure(
  caption: "Two-Stage Generation Process",
  table(
    columns: (auto, 1fr, 1fr, auto),
    [*Stage*], [*Input*], [*Output*], [*Purpose*],
    [Stage 1], [Augmented Prompt], [Detailed Analysis], [Explain verdict reasoning],
    [Stage 2], [Analysis + Verdict Options], [Single Word Verdict], [Standardize output],
  ),
) <tbl-generation-flow>

Local inference on the Ollama runtime is done in the generation stage and is offered as a simple. however, user-friendly interface to execute different open-source language models. The system imple­ ment matching fuzzy matching on the verdict generated to deal with variations among model outputs, as various expressions of the same ideas (like the ones of appears supported or unsupported) require. to be mapped to the standard categories of verdicts. This fuzzy matching two stage approach. guarantees quality and stability in the classification of verdict even when there are differences in the language model. response style.

== Small Language Model (SLM)

The Small Language Model (SLM) is the generative component of the fact- checking system, processing augmented prompts to produce verdicts and explanations. In contrast to cloud-based large language models, which are costly to call API and are more privacy-threatening. concerns, this project uses locally-executing SLMs which can run on consumer grade. hardware. This part discusses the reasons why SLMs were selected in this project, and the model. selection, and the way Ollama facilitates an easy integration.

=== Why Using SLM

The choice on the utilization of Small Language Models instead of the bigger cloud-based alternatives was. motivated by a number of interrelated factors which follow the major goals of the project in the form of acces. sibility, privacy, and sustainability. There is a detailed comparison in @tbl-slm-comparison. SLMs, LLMs, and cloud APIs on major dimensions that are pertinent to this fact-checking application.

#figure(
  caption: "SLM vs LLM vs Cloud API Comparison",
  table(
    columns: (1fr, auto, auto, auto),
    [*Dimension*], [*SLM (This Project)*], [*LLM (7B+)*], [*Cloud API*],
    [Parameters], [0.6--3B], [7B+], [Unknown],
    [RAM Required], [1--4 GB], [8--32 GB], [0 GB (local)],
    [GPU Needed], [Optional], [Recommended], [None],
    [Inference Speed], [Fast (CPU)], [Moderate], [Depends on API],
    [Per-Query Cost], [0 USD], [0 USD], [0.001--0.05 USD],
    [Data Privacy], [Complete], [Complete], [Partial],
    [Offline Capable], [Yes], [Yes], [No],
    [Setup Complexity], [Low], [Medium], [Low],
  ),
) <tbl-slm-comparison>

#figure(
  caption: "Benefits of Using SLM for Fact-Checking",
  table(
    columns: (1fr, 1fr),
    [*Benefit*], [*Description*],
    [Resource Efficiency], [Runs on consumer CPU, no GPU required],
    [Zero Operating Cost], [No per-query API fees, unlimited queries],
    [Complete Privacy], [Data never leaves local machine],
    [Offline Operation], [Works without internet connection],
    [Fast Inference], [Seconds instead of minutes per query],
    [Full Control], [No vendor lock-in or API changes],
  ),
) <tbl-slm-benefits>

This Bangla fact-checking specifically bears attention to the resource efficiency of SLMs. use case. An inference of a 0.6 billion parameter model such as the qwen3:0.6b can be executed on a standard. laptop CPU, and the system is made available to the users without costly GPU hardware. This is especially essential in such areas as Bangladesh where there is limited availability to high-end computing. there can be a shortage of resources. The zero operating cost enables unlimited queries without financial. constraints, which is critical to the educational and research applications. Furthermore, the complete privacy guarantee implies that sensitive user queries and claims will never be fed through. to third parties, the legitimate privacy concerns in fact-checking appli­ cations.

=== Model Selection: qwen3:0.6b

The qwen3:0.6b model was chosen as the main SLM in this project due to its appraisal. a number of variants such as llama3.2:1b and sarvam-1. This model has been selected on the basis of. its balance of performance, multilingual capabilities, and availability through the Ollama platform. @tbl-model-specs shows the important specifications of qwen3:0.6b that were used to select it. decision.

#figure(
  caption: "qwen3:0.6b Model Specifications",
  table(
    columns: (1fr, 1fr),
    [*Specification*], [*Value*],
    [Model Name], [qwen3:0.6b],
    [Parameters], [600 Million],
    [Developer], [Alibaba Cloud],
    [Context Length], [8,192 tokens],
    [Quantization], [Q4_K_M (default)],
    [Model Size], [~490 MB],
    [Languages], [Multilingual (including Bengali)],
    [Platform], [Ollama],
  ),
) <tbl-model-specs>

@tbl-models-tested is the comparison of the models, which were tested in the course of the development. process, explaining why qwen3:0.6b was the most desirable.

#figure(
  caption: "Models Evaluated for Fact-Checking",
  table(
    columns: (1fr, auto, auto, auto),
    [*Model*], [*Size*], [*Bengali Support*], [*Selection*],
    [qwen2.5:1.5b], [986 MB], [Limited], [Initial testing],
    [*qwen3:0.6b*], [*490 MB*], [*Moderate*], [*#text(weight: "bold")[Selected]*],
    [llama3.2:1b], [1.3 GB], [Good], [Tested],
    [sarvam-1], [1.5 GB], [Excellent (Indic)], [Future option],
  ),
) <tbl-models-tested>

The qwen3:0.6b model is a good compromise between size and capability. While larger. and models such as sarvam-1 provide improved language knowledge in Bengali, qwen3:0.6b model. small footprint means that it can run on any modern laptop without GPU acceleration. The multilingual base of the model offers rational assistance to Bengali text processing, to make it fit in the first implementation of this fact-checking system. Future work could consider moving to bigger models with the advancement of hardware capabilities.

=== Ollama Integration

Ollama is the local runtime of language models, offering. a single API that hides complexity in model management and inference. This integration allows the fact-checking system to take advantage of strong open-source models as well. having complete control of data and infrastructure. The diagram on @fig-ollama-flow shows the fitting of Ollama into. the overall system architecture.

#figure(
  caption: "Ollama Integration Architecture",
  diagram(
    cell-size: (25mm, 12mm),
    node((0, 0), shape: "rect", fill: rgb("e3f2fd"), stroke: 1pt)[Fact Checker\nAPI],
    edge("->"),
    node((1, 0), shape: "rect", fill: rgb("e3f2fd"), stroke: 1pt)[Ollama\nClient],
    edge("->"),
    node((2, 0), shape: "rect", fill: rgb("e3f2fd"), stroke: 1pt)[qwen3:0.6b\nModel],
    edge("->"),
    node((3, 0), shape: "rect", fill: rgb("e3f2fd"), stroke: 1pt)[Generated\nResponse],
  ),
) <fig-ollama-flow>

The table (@tbl-ollama-config) shows the configuration parameters that are to be used in Ollama integration in this project.

#figure(
  caption: "Ollama Configuration Parameters",
  table(
    columns: (1fr, 1fr, 1fr),
    [*Parameter*], [*Value*], [*Description*],
    [OLLAMA_MODEL], [qwen3:0.6b], [Model to use for inference],
    [LLM_PROVIDER], [ollama], [Local inference backend],
    [API Endpoint], [localhost:11434], [Ollama server address],
    [Timeout], [120 seconds], [Max wait for response],
    [Stream], [false], [Disable streaming response],
  ),
) <tbl-ollama-config>

#figure(
  caption: "LLM Runtime Comparison",
  table(
    columns: (1fr, auto, auto, auto, auto),
    [*Runtime*], [*Setup*], [*Offline*], [*Model Variety*], [*Selection*],
    [Ollama], [Easy], [Yes], [Many], [#text(weight: "bold")[Selected]],
    [llama.cpp], [Hard], [Yes], [Many], [Complex setup],
    [HuggingFace API], [Easy], [No], [Many], [Requires internet],
    [vLLM], [Medium], [Yes], [Limited], [GPU required],
  ),
) <tbl-llm-runtime>

@tbl-llm-runtime is a comparison of options in LLM runtime. Ollama was chosen as it offers the easiest configuration and a single API to manage the models, quantize them automatically, and simple pull command switching of models. In contrast to llama.cpp which needs.<|human|>Contrary to llama.cpp that needs. Ollama is compatible with complex build processes, and HuggingFace API that needs to be connected to the internet. is the simplest to deploy locally and yet has the most functionality.

The Ollama integration has a number of operational benefits that make it perfect in this. deployment scenario. First, control of models is streamlined by simple pull. on-demand model downloading command. Second, the same is possible with the unified API format. code to be able to work with other models with only minor changes to the model name, makes it easier. exploratory work on different models. Third, quantization is done automatically by Ollama, saving memory without drastically degrading quality. Local character of Ollama. guarantees the system of fact-checking can work without the internet, enabling it to be consistent even when the network connection is unreliable.
