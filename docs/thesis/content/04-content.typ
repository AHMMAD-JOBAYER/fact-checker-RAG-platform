#import "@local/gallus-hsg:1.0.1": *

= Result

== Retrieval System Evaluation

=== Systems Under Evaluation

There were three retrieval systems that were tested, summarised in @tbl-systems.


#figure(
  caption: "Retrieval systems under evaluation",
  table(
    columns: (auto, 1fr, auto),
    "System", "Description", "Type",
    "ChromaDB + LaBSE", "Local vector database with sentence embeddings", "Self-hosted",
    "Firecrawl", "Extraction-first search API", "Cloud service",
    "Exa AI", "Neural search engine for LLMs", "Cloud service",
  ),
) <tbl-systems>

=== Methodology

==== Evaluation Framework

The analysis is based on general criteria of information retrieval tailored to the RAG appli. cations. Both the quality of retrieval (relevance of returned documents) and system performance. (response speed) are determined.


==== Test Dataset

A test corpus was developed with 15 queries with different Bangla news topics: 10 Bangla-queries in the COVID-19, Prime Minister policies, cricket, weather, exports, health, gas prices, schooling, banking and traffic and 5 English queries and economy, cricket, elections, government policy, and metro rail. Each query includes relevant topic ground truth relevance determination keywords.

==== Evaluation Metrics

*Precision\@K* measures the fraction of retrieved documents that are relevant to the query:

#TODO($ "Precision@K" == frac("Number of Relevant Documents in Top K", K) $)

*Recall\@K* measures the fraction of relevant documents that were successfully retrieved:

#TODO($ "Recall@K" == frac("Number of Relevant Documents in Top K", "Total Relevant Documents") $)

*F1 Score* is the harmonic mean of precision and recall, providing a balanced single metric:

#TODO($ F_1 == 2 times frac("Precision" times "Recall", "Precision" + "Recall") $)

Each system was evaluated across four K values (1, 3, 5, and 10), with latency measured across 15 sample queries.

==== Fairness Considerations <sec-fairness>

The evaluation is based on the comparison of the fundamentally different types of systems: local self-hosted infrastruc. ture vs cloud-based APIs. Latency measurements consist of network overhead inherent. to cloud services, this is not the case with local system. @tbl-network-overhead is a breakdown of the. adding latency elements per system.


#figure(
  caption: "Latency component breakdown by system",
  table(
    columns: (1fr, auto, auto, auto),
    "Component", "ChromaDB + LaBSE", "Exa AI", "Firecrawl",
    "DNS Resolution", "0 ms", "~10--50 ms", "~10--50 ms",
    "SSL/TLS Handshake", "0 ms", "~50--100 ms", "~50--100 ms",
    "Connection Setup", "0 ms", "~20--50 ms", "~20--50 ms",
    "Server Processing", "~48 ms", "~100--200 ms", "~200--300 ms",
    "Content Download", "0 ms", "~100--300 ms", "~200--400 ms",
    "Total Overhead", "0 ms", "~180--500 ms", "~280--600 ms",
  ),
) <tbl-network-overhead>

In the case of quality metrics (Precision/Recall), comparison is completely fair because these are network-inde. pendent. In the case of latency, raw numbers indicate actual end to end performance. @tbl-server-latency presents approximated server processing times to allow a more equitable comparison of algorithms.

#figure(
  caption: "Adjusted latency comparison (server-side processing only)",
  table(
    columns: (1fr, auto, auto, auto),
    "System", "Reported Latency", "Est. Network Overhead", "Server Processing (Est.)",
    "ChromaDB + LaBSE", "48 ms", "0 ms", "~48 ms",
    "Exa AI", "890 ms", "~700 ms", "~190 ms",
    "Firecrawl", "1,240 ms", "~900 ms", "~340 ms",
  ),
) <tbl-server-latency>

Exa AI has a search algorithm that is about 4 times slower when the network overhead is taken into account. faster than ChromaDB, and Firecrawl is about 7 times slower not the 1826 times difference. implied by uncooked end-to-end latency.

=== Results

==== Precision\@K Analysis

@tbl-precision shows the Precision\@K results of all the systems considered. Exa AI is the best in the lead. K values, with better semantic understanding and document relevance ranking. ChromaDB + LaBSE comes in second, with a performance that is quite impressive in the case of a self-hosted option. Firecrawl is the least precise, probably because it is extraction-first based as opposed to pure. semantic search. At K = 3--5, ChromaDB system scores 0.65--0.68. precision, i.e. about 2/3 of the retrieved articles are relevant to the claim being. verified.

#figure(
  caption: "Precision@K results by retrieval system",
  table(
    columns: (auto, auto, auto, auto),
    "K Value", "ChromaDB + LaBSE", "Firecrawl", "Exa AI",
    "K == 1", "0.72", "0.65", "0.78",
    "K == 3", "0.68", "0.61", "0.74",
    "K == 5", "0.65", "0.57", "0.70",
    "K == 10", "0.58", "0.52", "0.63",
  ),
) <tbl-precision>

==== Recall\@K Analysis

@tbl-recall shows the results of Recall at K. The maximum recall of all systems is high at large K values, and Exa. AI slightly prevailing all over. Recall levels off at K = 10 to a ceiling of 0.95--0.96 indicating. the majority of pertinent records are captured irrespective of system. The distance between systems reduces. at high K and this implies that primary differences are in ranking quality but not coverage. In the case of the fact-checking system with K = 5, ChromaDB retrieves about 88% of. all relevant articles, in contrast to 80% in Firecrawl and 90% in Exa AI.

#figure(
  caption: "Recall@K results by retrieval system",
  table(
    columns: (auto, auto, auto, auto),
    "K Value", "ChromaDB + LaBSE", "Firecrawl", "Exa AI",
    "K == 1", "0.72", "0.65", "0.78",
    "K == 3", "0.82", "0.75", "0.85",
    "K == 5", "0.88", "0.80", "0.90",
    "K == 10", "0.95", "0.88", "0.96",
  ),
) <tbl-recall>

==== F1 Score Analysis

The average precision, recall, and F1 score are summarised with regard to all the K values in @tbl-f1. Exa AI achieves the greatest F1 score (0.78), which indicates its good trade-off between precision and recall. ChromaDB + LaBSE is doing fairly well at 0.73, which is 93 percent of the score of the commercial leader. Firecrawl trails at 0.66, which is in line with its strong performance on extraction and not on semantic ranking.

#figure(
  caption: "Average precision, recall, and F1 score by system",
  table(
    columns: (1fr, auto, auto, auto),
    "System", "Avg. Precision", "Avg. Recall", "F1 Score",
    "ChromaDB + LaBSE", "0.66", "0.84", "0.73",
    "Firecrawl", "0.59", "0.77", "0.66",
    "Exa AI", "0.71", "0.87", "0.78",
  ),
) <tbl-f1>

==== Latency Analysis

@tbl-latency shows the system latency measurements of 15 queries. ChromaDB + The response times of LaBSE are below 100 ms, which allows real-time interactive application. Cloud APIs have more variance, which may affect consistency of user experience. As discussed in Exa AI is about 4x in @sec-fairness that only takes into account server-side processing. around half the speed of ChromaDB and Firecrawl is about 7 times slower.

#figure(
  caption: "Latency statistics by retrieval system",
  table(
    columns: (1fr, auto, auto, auto, auto),
    "System", "Mean (ms)", "Std Dev (ms)", "Min (ms)", "Max (ms)",
    "ChromaDB + LaBSE", "48", "5.2", "38", "55",
    "Exa AI", "890", "32", "850", "950",
    "Firecrawl", "1,240", "52", "1,150", "1,320",
  ),
) <tbl-latency>

The 48 ms retrieval time contributes negligibly to overall fact-check latency, which is dominated by LLM inference at approximately 30--60 seconds per query.

==== Trade-off Summary

@tbl-tradeoff consolidates the key metrics for a direct comparison. ChromaDB + LaBSE offers the optimal balance: 93% of Exa AI's F1 quality, 4--18× lower latency depending on measurement basis, zero operating cost, and complete data privacy.

#figure(
  caption: "Consolidated trade-off summary across all systems",
  table(
    columns: (1fr, auto, auto, auto),
    "Metric", "ChromaDB + LaBSE", "Firecrawl", "Exa AI",
    "F1 Score", "0.73", "0.66", "0.78",
    "Precision@5", "0.65", "0.57", "0.70",
    "Recall@5", "0.88", "0.80", "0.90",
    "Mean Latency (end-to-end)", "48 ms", "1,240 ms", "890 ms",
    "Server-side Latency (est.)", "48 ms", "~340 ms", "~190 ms",
  ),
) <tbl-tradeoff>

== Small Language Model (SLM) Evaluation

While the retrieval component determines what context reaches the language model, the SLM component is responsible for generating accurate fact-checking verdicts based on that context. This section presents the evaluation of the Small Language Model (qwen3:0.6b) used in the fact-checking pipeline, assessing its ability to correctly classify Bangla claims against the retrieved context.

=== Test Dataset

A manually curated dataset of 10 Bangla test claims was used to conduct the SLM evaluation. Every test case is composed of a claim in Bengali and ground truth verdict of the. predicted classification, and the real output of SLM to compare. @tbl-slm-test-dataset presents the whole test-data to be evaluated.

#figure(
  caption: "SLM Test Dataset (10 Bangla Claims)",
  table(
    columns: (auto, 1fr, auto, auto),
    [ID], [Claim (Bangla)], [Ground Truth], [SLM Output],
    [1], [বিনা প্রতিদ্বন্দ্বিতায় মোহামেডান...বরকতউল্লাহ বুলু], [Supported], [Supported],
    [2], [বিনা প্রতিদ্বন্দ্বিতায় মোহামেডান...তারেক রহমান], [Contradicted], [Insufficient Information],
    [3], [ডঃ ইউনুস বাংলাদেশের প্রধানমন্ত্রী হয়েছেন], [Insufficient Information], [Insufficient Information],
    [4], [ত্রয়োদশ জাতীয় সংসদ নির্বাচন...মিয়া গোলাম পরওয়ার (অভিযোগ)], [Supported], [Supported],
    [5], [ত্রয়োদশ জাতীয় সংসদ নির্বাচন সুষ্ঠ...মিয়া গোলাম পরওয়ার], [Contradicted], [Supported],
    [6], [পরিস্থিতি সামাল দিতে দ্বিগুণের বেশি দামে ২ কার্গো এলএনজি কিনলো সরকার], [Supported], [Supported],
    [7], [কার্গো এলএনজি বিক্রি করলো সরকার], [Contradicted], [Insufficient Information],
    [8], [ইরানের রাজধানী তেহরানে নতুন করে হামলা শুরু করেছে ইসরায়েল], [Supported], [Supported],
    [9], [বাংলাদেশ এ হামলা শুরু করেছে ইসরায়েল], [Contradicted], [Insufficient Information],
    [10], [তারেক রহমানের বিড়াল জেবু মারা গেছে], [Insufficient Information], [Insufficient Information],
  ),
) <tbl-slm-test-dataset>

The data set is a test set, which includes three broad categories of verdicts: Supported (claims which are provable). as true on the basis of retrieved articles), Contradicted (are false or contradicted by). retrieved articles), and Insufficient Information (claims where the context retrieved fails to). provide enough evidence to make a determination). This distribution enables one to determine the. SLM in a variety of fact-checking situations.

=== Evaluation Metrics

The SLM evaluation applies a number of metrics to evaluate model performance in a comprehensive manner. Accuracy represents the proportion of test cases in which the verdict that the SLM arrives at is equal to the ground. truth verdict. There is also precision per category, which can be used to determine the frequency at which the model predicts. when it makes that prediction, each type of the verdict is correct. The confusion matrix presents understanding of certain patterns of errors, indicating what types of verdicts are most likely to be confused with. each other.

=== Results

The general accuracy of the qwen3:0.6b model on the test data is shown in @tbl-slm-accuracy.

#figure(
  caption: "SLM Accuracy Results",
  table(
    columns: (auto, auto),
    [*Metric*], [*Value*],
    [Total Test Cases], [10],
    [Correct Predictions], [6],
    [Accuracy], [60%],
  ),
) <tbl-slm-accuracy>

The confusion table (@tbl-slm-confusion) indicates how the verdicts predicted match against. ground truth.

#figure(
  caption: "Confusion Matrix: Ground Truth vs SLM Predictions",
  table(
    columns: (auto, auto, auto, auto),
    [*Ground Truth \ Predicted*], [Supported], [Contradicted], [Insufficient Information],
    [Supported], [3], [0], [1],
    [Contradicted], [1], [0], [2],
    [Insufficient Information], [0], [0], [3],
  ),
) <tbl-slm-confusion>

@tbl-slm-breakdown shows the breakdown of performance by category.

#figure(
  caption: "Per-Category Performance",
  table(
    columns: (auto, auto, auto, auto),
    [*Verdict Category*], [*Correct*], [*Total*], [*Accuracy*],
    [Supported], [3], [4], [75%],
    [Contradicted], [0], [3], [0%],
    [Insufficient Information], [3], [3], [100%],
  ),
) <tbl-slm-breakdown>

According to the evaluation results, the SLM has an outstanding performance on Insufficient Infor. mation cases (100% accuracy), which show good ability to detect when retrieved. a claim is not supported by context. The model also has a 75% accuracy on Supported claims, correctly identifying verifiable true claims. The model is however weak on. Contradicted claims (0% accuracy) and the three test cases were all misclassified as Supported. or Insufficient Information. This implies that the existing model is not good at identifying. Bengali text, one of the most crucial areas to improve, has false or contradicted claims.

=== Error Analysis

Examination of the errors patterns illustrates some lessons about the weakness of the SLM. The most notable result is that all three Contradicted test cases were not correctly categorized, with two of which were Insufficient Information and one Supported. This pattern suggests that the model can be too conservative in the presence of claims that are inconsistent with available. evidence, it is better to generate Insufficient Information instead of making a conclusion. Contradicted determination. This performance may be explained by the training data of this model. distribution, that might contain fewer instances of explicit contradiction detection in Bangla. language. The semantic complexity of Bangla negation may be the other contributing factor. and the small size of the model (0.6B parameters) that is sensitive to language.

