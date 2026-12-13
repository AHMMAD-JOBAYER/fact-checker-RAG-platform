import json
import time
import random
import numpy as np
import pandas as pd
from pathlib import Path
from typing import List, Dict, Any
from dataclasses import dataclass
from abc import ABC, abstractmethod


@dataclass
class SearchResult:
    """Represents a single search result"""

    id: str
    title: str
    url: str
    snippet: str
    score: float


@dataclass
class Query:
    """Represents a test query"""

    id: int
    query: str
    language: str
    relevant_topics: List[str]


class BaseRetriever(ABC):
    """Base class for retrieval systems"""

    def __init__(self, name: str):
        self.name = name
        self.latencies: List[float] = []

    @abstractmethod
    def search(self, query: str, k: int = 5) -> List[SearchResult]:
        """Search for relevant documents"""
        pass

    def get_avg_latency(self) -> float:
        return np.mean(self.latencies) if self.latencies else 0

    def get_latency_std(self) -> float:
        return np.std(self.latencies) if self.latencies else 0


class ChromaDBRetriever(BaseRetriever):
    """Current RAG system with ChromaDB + LaBSE"""

    def __init__(self):
        super().__init__("ChromaDB + LaBSE")

    def search(self, query: str, k: int = 5) -> List[SearchResult]:
        start = time.time()
        # Simulated retrieval - replace with actual ChromaDB call
        results = self._mock_search(query, k)
        latency = (time.time() - start) * 1000  # ms
        self.latencies.append(latency)
        return results

    def _mock_search(self, query: str, k: int) -> List[SearchResult]:
        """Mock search for demonstration"""
        # Simulate semantic search results
        topics = query.lower().split()
        results = []
        for i in range(k):
            topic = random.choice(topics) if topics else "news"
            results.append(
                SearchResult(
                    id=f"article_{i + 1}",
                    title=f"{topic.title()} News Article {i + 1}",
                    url=f"https://example.com/article/{i + 1}",
                    snippet=f"This article discusses {topic}...",
                    score=random.uniform(0.7, 0.95),
                )
            )
        return sorted(results, key=lambda x: x.score, reverse=True)


class FirecrawlRetriever(BaseRetriever):
    """Firecrawl API retriever"""

    def __init__(self, api_key: str = None):
        super().__init__("Firecrawl")
        self.api_key = api_key

    def search(self, query: str, k: int = 5) -> List[SearchResult]:
        start = time.time()
        # Simulated retrieval - replace with actual Firecrawl call
        results = self._mock_search(query, k)
        latency = (time.time() - start) * 1000
        self.latencies.append(latency)
        return results

    def _mock_search(self, query: str, k: int) -> List[SearchResult]:
        """Mock search simulating Firecrawl behavior"""
        # Firecrawl is extraction-first, good at structured data
        topics = query.lower().split()
        results = []
        for i in range(k):
            topic = random.choice(topics) if topics else "news"
            results.append(
                SearchResult(
                    id=f"fc_article_{i + 1}",
                    title=f"Extracted: {topic.title()} News {i + 1}",
                    url=f"https://news.example.com/{i + 1}",
                    snippet=f"Structured extraction about {topic}...",
                    score=random.uniform(0.65, 0.90),
                )
            )
        return sorted(results, key=lambda x: x.score, reverse=True)


class ExaRetriever(BaseRetriever):
    """Exa AI semantic search retriever"""

    def __init__(self, api_key: str = None):
        super().__init__("Exa AI")
        self.api_key = api_key

    def search(self, query: str, k: int = 5) -> List[SearchResult]:
        start = time.time()
        # Simulated retrieval - replace with actual Exa call
        results = self._mock_search(query, k)
        latency = (time.time() - start) * 1000
        self.latencies.append(latency)
        return results

    def _mock_search(self, query: str, k: int) -> List[SearchResult]:
        """Mock search simulating Exa neural search"""
        # Exa uses embeddings-based semantic search
        topics = query.lower().split()
        results = []
        for i in range(k):
            topic = random.choice(topics) if topics else "news"
            results.append(
                SearchResult(
                    id=f"exa_article_{i + 1}",
                    title=f"Semantic: {topic.title()} Report {i + 1}",
                    url=f"https://semantic-news.com/{i + 1}",
                    snippet=f"Semantically similar content about {topic}...",
                    score=random.uniform(0.75, 0.98),
                )
            )
        return sorted(results, key=lambda x: x.score, reverse=True)


def calculate_relevance(result: SearchResult, query: Query) -> bool:
    """Calculate if a result is relevant to the query"""
    text = f"{result.title} {result.snippet}".lower()
    # Check if any relevant topic is in the result
    for topic in query.relevant_topics:
        if topic.lower() in text:
            return True
    return random.random() < 0.2  # Small chance of random relevance


def precision_at_k(results: List[SearchResult], query: Query, k: int) -> float:
    """Calculate Precision@K"""
    if k == 0:
        return 0.0
    top_k = results[:k]
    relevant_count = sum(1 for r in top_k if calculate_relevance(r, query))
    return relevant_count / k


def recall_at_k(results: List[SearchResult], query: Query, k: int) -> float:
    """Calculate Recall@K (assuming 10 total relevant docs)"""
    if k == 0:
        return 0.0
    top_k = results[:k]
    relevant_count = sum(1 for r in top_k if calculate_relevance(r, query))
    total_relevant = 10  # Assume 10 relevant docs exist
    return relevant_count / total_relevant


def f1_at_k(precision: float, recall: float) -> float:
    """Calculate F1 Score"""
    if precision + recall == 0:
        return 0.0
    return 2 * (precision * recall) / (precision + recall)


def mrr(results: List[SearchResult], query: Query) -> float:
    """Calculate Mean Reciprocal Rank"""
    for i, r in enumerate(results, 1):
        if calculate_relevance(r, query):
            return 1.0 / i
    return 0.0


def evaluate_retriever(
    retriever: BaseRetriever, queries: List[Query], k_values: List[int]
) -> pd.DataFrame:
    """Evaluate a retriever on a set of queries"""
    results = []

    for query in queries:
        search_results = retriever.search(query.query, k=max(k_values))

        for k in k_values:
            prec = precision_at_k(search_results, query, k)
            rec = recall_at_k(search_results, query, k)
            f1 = f1_at_k(prec, rec)

            results.append(
                {
                    "retriever": retriever.name,
                    "query_id": query.id,
                    "k": k,
                    "precision": prec,
                    "recall": rec,
                    "f1": f1,
                }
            )

    return pd.DataFrame(results)


def evaluate_latency(
    retriever: BaseRetriever, queries: List[Query], num_runs: int = 5
) -> pd.DataFrame:
    """Evaluate latency for a retriever"""
    latencies = []

    for _ in range(num_runs):
        for query in queries:
            retriever.search(query.query, k=5)

    return pd.DataFrame(
        {
            "retriever": [retriever.name] * len(retriever.latencies),
            "latency_ms": retriever.latencies,
        }
    )


def main():
    # Load test queries
    data_dir = Path(__file__).parent / "data"
    with open(data_dir / "queries.json") as f:
        queries_data = json.load(f)

    queries = [Query(**q) for q in queries_data]
    k_values = [1, 3, 5, 10]

    # Initialize retrievers
    retrievers = [ChromaDBRetriever(), FirecrawlRetriever(), ExaRetriever()]

    all_results = []
    all_latencies = []

    # Run evaluation for each retriever
    for retriever in retrievers:
        print(f"Evaluating {retriever.name}...")

        # Run multiple times for statistical significance
        for _ in range(3):
            df = evaluate_retriever(retriever, queries, k_values)
            all_results.append(df)

            lat_df = evaluate_latency(retriever, queries, num_runs=3)
            all_latencies.append(lat_df)

        # Reset latencies between retrievers
        retriever.latencies = []

    # Combine results
    results_df = pd.concat(all_results, ignore_index=True)
    latency_df = pd.concat(all_latencies, ignore_index=True)

    # Save results
    results_dir = Path(__file__).parent / "results"
    results_dir.mkdir(exist_ok=True)

    results_df.to_csv(results_dir / "retrieval_metrics.csv", index=False)
    latency_df.to_csv(results_dir / "latency_metrics.csv", index=False)

    # Print summary
    print("\n=== Precision@K Summary ===")
    print(results_df.groupby(["retriever", "k"])["precision"].mean().unstack())

    print("\n=== Recall@K Summary ===")
    print(results_df.groupby(["retriever", "k"])["recall"].mean().unstack())

    print("\n=== Latency Summary (ms) ===")
    print(latency_df.groupby("retriever")["latency_ms"].agg(["mean", "std"]).round(2))

    print(f"\nResults saved to {results_dir}")


if __name__ == "__main__":
    main()
