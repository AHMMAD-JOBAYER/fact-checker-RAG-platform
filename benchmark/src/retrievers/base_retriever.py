"""Base retriever interface"""

from abc import ABC, abstractmethod
from dataclasses import dataclass
from typing import List


@dataclass
class SearchResult:
    """Represents a single search result"""

    id: str
    title: str
    url: str
    snippet: str
    score: float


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
        import numpy as np

        return np.mean(self.latencies) if self.latencies else 0

    def get_latency_std(self) -> float:
        import numpy as np

        return np.std(self.latencies) if self.latencies else 0
