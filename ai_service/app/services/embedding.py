"""Deterministic, dependency-free text embeddings.

The baseline uses signed hashing of unigrams and bigrams (the "hashing trick").
It is not a semantic model: it is a reproducible vector representation that
lets the service run without downloading a model and gives the rest of the
pipeline a stable interface. ``TextEmbedder`` is the seam where a Vietnamese or
multilingual sentence-transformer can be plugged in later without changing the
ranking code.
"""

from __future__ import annotations

import hashlib
import math
from typing import Protocol, Sequence

from app.config import EMBEDDING_DIMENSION
from app.services.preprocessing import tokenize


class TextEmbedder(Protocol):
    dimension: int

    def embed(self, text: str) -> tuple[float, ...]: ...


def cosine_similarity(
    left: Sequence[float], right: Sequence[float]
) -> float:
    """Cosine similarity, returning 0.0 when either vector is empty."""

    if len(left) != len(right):
        raise ValueError("Vectors must have the same dimension.")
    dot = sum(a * b for a, b in zip(left, right))
    left_norm = math.sqrt(sum(a * a for a in left))
    right_norm = math.sqrt(sum(b * b for b in right))
    if left_norm == 0.0 or right_norm == 0.0:
        return 0.0
    # Floating-point error can push the result slightly outside [-1, 1].
    return max(-1.0, min(1.0, dot / (left_norm * right_norm)))


class HashingEmbedder:
    """Signed feature hashing over word unigrams and bigrams."""

    def __init__(
        self, dimension: int = EMBEDDING_DIMENSION, *, use_bigrams: bool = True
    ) -> None:
        if dimension < 8:
            raise ValueError("Embedding dimension must be at least 8.")
        self.dimension = dimension
        self.use_bigrams = use_bigrams

    def _features(self, text: str) -> list[str]:
        tokens = tokenize(text)
        features = list(tokens)
        if self.use_bigrams:
            features.extend(
                f"{tokens[index]}~{tokens[index + 1]}"
                for index in range(len(tokens) - 1)
            )
        return features

    def embed(self, text: str) -> tuple[float, ...]:
        vector = [0.0] * self.dimension
        for feature in self._features(text):
            digest = hashlib.blake2b(feature.encode("utf-8"), digest_size=8).digest()
            index = int.from_bytes(digest[:4], "big") % self.dimension
            sign = 1.0 if digest[4] & 1 else -1.0
            vector[index] += sign

        norm = math.sqrt(sum(value * value for value in vector))
        if norm == 0.0:
            return tuple(vector)
        return tuple(value / norm for value in vector)
