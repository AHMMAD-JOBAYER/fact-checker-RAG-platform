import torch
from chromadb import Documents, EmbeddingFunction, Embeddings
from sentence_transformers import SentenceTransformer


class HuggingFaceEmbeddingFunction(EmbeddingFunction[Documents]):
    def __init__(self, model_name: str = "sentence-transformers/LaBSE"):
        super().__init__()
        self.model: SentenceTransformer = SentenceTransformer(
            model_name_or_path=model_name,
            device="cuda" if torch.cuda.is_available() else "cpu",
            trust_remote_code=True,
        )

    def __call__(self, input: Documents) -> Embeddings:
        return self.model.encode(input, convert_to_numpy=True).tolist()
