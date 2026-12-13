#import "@local/gallus-hsg:1.0.1": *

= Introduction and Background <chapter1>
== Introductions
The growing proliferation of fake news in the modern online environment is a threat to the present world of societies.  

The dominance of the social media and online news media contributes to the rapid spread of fake news to all parts of the world in just a few minutes.  

This is a common occurrence in all linguistic milieus, but speakers of low-resource languages are disfavored in that fact-checking tools mainly focus on English and other high-resource languages.  

A case in point of a large linguistic group affected by this gap is the Bangladesh with more than 230 million speakers of Bengali (Bangla). The lack of fact-checking equipment that is language-specific to Bangali makes millions of users vulnerable to fake information, deprived of available checking systems.  

The solutions that prevail are mostly based on the cloud-based application programming interfaces that have recurrent costs and require constant internet integration and raise privacy concerns, as the user data is transmitted to third-party services.  

The current project is aimed at alleviating these barriers by creating a Fact-Checker Retrieval-Augmented Generation (RAG) Platform a specialized automated fact-checking engine of the content of Bangali news.  

The platform uses a Retrieval -Augmented Generation design, which integrates modern natural-language processing designs with local large-language models that preserve privacy.  

Unlike cloud-based equivalents, this system can run on any consumer-friendly hardware and this makes it affordable to academic institutions, research organizations, and individual users who need affordable and privacy-aware fact-checking solutions.  

The system automatically gathers news articles based on Bangla RSS feeds, puts them into a vector database to be retrieved semantically, and uses large-language models to verify the claims by the retrieved contextual data.

== Problem Statements
The core problem this project tackles is the lack of automated fact-checking tools for Bangla language content. Existing solutions suffer from several limitations:

- The amount of information generated online every day is far greater than what human fact-checkers can verify, allowing many false claims to remain unchecked

- Many existing automated fact-checking tools rely on simple keyword matching, making them ineffective when misinformation is slightly rephrased or paraphrased

- False information spreads across multiple languages, but most current fact-checking systems only support one language, leaving many communities unprotected

- Many systems only provide a simple true/false result without explaining the reasoning, which reduces user trust in the system

- Information changes quickly, and fact-checking systems must continuously update their knowledge to accurately verify claims about recent events

== Research Questions
+ How can LLM model be aware of latest news faster?  
+ Which is the better way for collecting latest news in an interval?
+ Can a Small Language Model (SLM) be much relaiable than Large Language model (LLM) in news verification system?
+ Can an Embedding model maintain context for multilingual news article (Bangla, English) vectors accurately?

== Objectives
+ To develop a news database instead of relying on search engine
+ To build a news collection pipeline that relies on RSS feeds of newsportals
+ To try out Small Language Model (SLM) for faster and less resource consuming response
+ To try out multilingual embedding model which best for both Bangla and English text
