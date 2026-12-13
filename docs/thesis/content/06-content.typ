#import "@preview/gallus-hsg:1.0.1": *

= Future Improvements

== Limitations

This assessment is associated with a number of limitations:

- *Query corpus:* 15 queries give a starting statistical background but small diversity across the full domain
- *Relevance judgement:* Automated relevance through keyword can not be completely accurate as per human editorial judgement
- *Static evaluation:* The outcomes are not sensitive to index freshness, data staleness or updates over time
- *Language balance:* The test is Bangla-oriented; scores might vary in case of English dominant query sets

== Future Improvements

To further improve retrieval quality, the following directions are recommended:

+ *Fine-tuned Bangla embeddings:* Train or fine-tune sentence embeddings specifically on a Bangla news corpus to better capture domain-specific semantics
+ *Cross-encoder reranking:* Add a reranking stage after initial retrieval to re-score candidates with higher accuracy
+ *Query expansion:* Use the LLM to expand queries with synonyms and related terms before retrieval
+ *Corpus expansion:* Incorporate additional Bangla news sources to improve coverage and recall
