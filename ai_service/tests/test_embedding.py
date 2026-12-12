"""Tests for the deterministic hashing embedder."""

from __future__ import annotations

import unittest

from app.services.embedding import HashingEmbedder, cosine_similarity


class EmbeddingTest(unittest.TestCase):
    def test_embeddings_are_deterministic_and_normalised(self) -> None:
        embedder = HashingEmbedder(dimension=128)
        first = embedder.embed("Dạy học cho trẻ em")
        second = embedder.embed("Dạy học cho trẻ em")
        self.assertEqual(first, second)
        self.assertAlmostEqual(cosine_similarity(first, second), 1.0, places=6)

    def test_empty_text_returns_zero_vector(self) -> None:
        embedder = HashingEmbedder(dimension=64)
        vector = embedder.embed("và của cho")
        self.assertTrue(all(value == 0.0 for value in vector))

    def test_cosine_of_zero_vector_is_zero(self) -> None:
        zero = (0.0, 0.0, 0.0)
        self.assertEqual(cosine_similarity(zero, zero), 0.0)

    def test_diacritics_do_not_change_embedding(self) -> None:
        embedder = HashingEmbedder(dimension=128)
        self.assertEqual(
            embedder.embed("Hà Nội"),
            embedder.embed("ha noi"),
        )

    def test_related_texts_share_signal(self) -> None:
        embedder = HashingEmbedder()
        related = cosine_similarity(
            embedder.embed("dạy học cho trẻ em"),
            embedder.embed("hỗ trợ học tập cho học sinh"),
        )
        self.assertGreater(related, 0.0)

    def test_mismatched_dimensions_raise(self) -> None:
        with self.assertRaises(ValueError):
            cosine_similarity((1.0, 0.0), (1.0,))


if __name__ == "__main__":
    unittest.main()
