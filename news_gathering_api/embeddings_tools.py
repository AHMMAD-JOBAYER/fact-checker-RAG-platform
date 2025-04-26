import torch
from sentence_transformers import SentenceTransformer


class HuggingFaceEmbeddingFunction:
    def __init__(self, model_name="sentence-transformers/LaBSE"):
        self.model = SentenceTransformer(
            model_name,
            device="cuda" if torch.cuda.is_available() else "cpu",
            trust_remote_code=True,
        )

    def __call__(self, input):
        return self.model.encode(input, convert_to_numpy=True).tolist()
