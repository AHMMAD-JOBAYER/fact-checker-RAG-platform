#import "@local/gallus-hsg:1.0.1": *

= Literature Review

Li et al. @li_use_2025 retrieval-augmented generation (RAG) models were used with GPT-4 to improve
automated fact-checking. It addresses the need of scalable and accurate verification to
counter COVID-19 misinformation. Next time it should be generalized to look outside the.
box beyond COVID-19 and optimize retrieval with a view to real-time usage.

Bai et al. @bai_large_2024 suggested the FCRV framework, which incorporates the claim extraction based on.
LLM using retrieval-augmented generation (RAG) to identify fake news in detail. It is motivated
by making it more challenging to distinguish AI-generated fake news on the Internet. Future
work may work on improving real time claim association and changing with developing misin.
formation strategies.

Niu et al. @niu_veract_2024 employed multi-stage RAG pipeline including GPT-4 Turbo and internal news search.
engines based on detecting fake news with plausible reasons. They obtained F1 score 91.7% on.
recent news datasets. The primary reason was to develop transparent fake news detection which
produces sound arguments to each decision. It is their weakness that they are dependent.
on external APIs which can be problematic in scaling and not advanced in real-time credibility.
assessment.

The system introduced by Nezafat et al. @nezafat_fake_2024 combines the Google with the real-time fake news detection system.
Mixtral-8x7B SMoE LLM search API in a RAG system. It was intended to decrease reliance.
on massive model training coupled with improving accuracy in the face of misinfor of fast spreading.
mation. Further development of newer open-source models like LLaMA3-70B and future work will involve refinement of newer models.
Ner: Improves source credibility evaluation, and retrieval. Mixtral-8x22B.
and richer embeddings. Two-step search and full-text scraping strategy can also be used to further.
enhance accuracy, especially subtle misinformation by credible sources.

Rafin et al. @rafin_fake_2025 suggested a new model that uses the state-of-the-art reasoning of GPT-4 in a
Retrieval-Augmented Generation (RAG) model. The approach based on RAG greatly.
achieves higher performance than baseline models, including zero-shot GPT-4, and a fine-tuned BanglaBERT.

Wu et al. @wu_fake_2024 explained how fake news detectors are vulnerable to LLM-based style attacks,
where a fake news can be reworded to resemble the style of writing of an actual journalism.
To alleviate this issue, they proposed SheepDog which is a style-agnostic fake news detector that.
combines task-specific language model back-ends with general-purpose LLMs in a multi-task.
paradigm of learning, with style-agnostic learning and content-based veracity attribution.
tion. Experimental outcomes of a number of real-world benchmarks show better resistance.
to adversarial manipulations using style. The authors suggest that as future work, it be extended.
framework to multi-modal misinformation detection, which allows the analysis of images and videos.
alongside textual content.

S. Habiba et al. @habiba_deep_2024 tackled the problem of low-resource Bangla fake news detection, where
limited labeled datasets and linguistic resources also make it difficult to detect it. They proposed
a deep learning model that is a Convolutional Neural Network (BFakeNewsCNN) and
pitted it against transformer-based language models like DistilBERT and RoBERTa, with the use of.
a labeled Bangla fake news dataset that is enriched. Transformer models performed better whereas.
accuracy compared to CNN model, the authors propose future efforts that are aimed at enhancing CNN.
performance, investigating CNNs and language models in ensemble, expanding.
datasets, explainability of models, and real-time deployment systems.

Most of the literature concentrates on historical news datasets in training models without the use of training models.
continuously updating them with the latest information. There are other studies that seek to answer this.
censorship through the use of web search methods to get access to more recent news. However, this
not only to include the latest news updates in the large language model, project aims to do so.
also to do it effectively by interconnecting the model to a database, to allow quicker information.
compared to web-based integration methods.

#figure(
  caption: [Comparative Table for Related Works],
  table(
    columns: 4,
    inset: 5pt,
    [*Authors*], [*Title*], [*Contribution*], [*Limitation/Future Work*],
    [Li et al (2025)@li_use_2025],
    [Use of Retrieval-Augmented Large Language Model for COVID-19 Fact-Checking: Development and Usability Study],
    [RAG-enhanced models consistently maintained high accuracy levels, closely mirroring ground-truth labels and significantly reducing hallucinations],
    [the system’s effectiveness in multilingual and low-resource settings remains limited],

    [Bai, Y. and Fu, K.(2024)@bai_large_2024],
    [A Large Language Model-based Fake News Detection  Framework with RAG Fact-Checking],
    [retrieval workflow effectively detects fictitious entities prevalent in AI-generated news by identifying claims lacking a basis in reality],
    [improving real-time claim linking and adapting to evolving misinformation strategies],

    [Niu et al. (2024)@niu_veract_2024],
    [VeraCT Scan: Retrieval-Augmented Fake News Detection with Justifiable Reasoning],
    [provide transparent evidence and reasoning to  support its conclusions],
    [desire to develop a smaller-sized LLM specifically for fake news detection],

    [Nezafat, M. V. and Samet, S. (2024)@nezafat_fake_2024],
    [Fake News Detection with Retrieval Augmented Generative  Artificial Intelligence],
    [harnessing Mixtral’s sophisticated language processing capabilities and RAG’s ability to access current information dynamically],
    [two-step search and full-text scraping could boost accu­ racy, especially against nuanced misinformation from credible sources],

    [Rafin et al. (2025)@rafin_fake_2025],
    [Fake News Detection in Bangladesh Using GPT-4 with  Retrieval-Augmented Generation],
    [RAG-based approach substantially outperforms baseline models, including zero-shot GPT-4 and a fine-tuned BanglaBERT],
    [It cannot verify claims about breaking news events that have not yet been covered by the trusted source],

    [Wu et al. (2024)@wu_fake_2024],
    [Fake News in Sheep's Clothing: Robust Fake News  Detection Against LLM-Empowered Style Attacks],
    [style-robust fake news detector that prioritizes content over style in determining news veracity],
    [more resilient and adaptable models in the ever-changing online  landscape],

    [S. Habiba et al. (2024)@habiba_deep_2024],
    [Deep Learning Solutions for Detecting Bangla Fake News: A CNN-Based Approach],
    [models such as DistilBERT and RoBERTa achieve remarkable accuracies of 94.5% and 94.3%],
    [improving CNN performance, exploring ensemble methods combining CNNs and language models],
  ),
)

