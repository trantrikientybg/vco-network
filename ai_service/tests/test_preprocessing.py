"""Tests for text normalisation."""

from __future__ import annotations

import unittest

from app.services.preprocessing import fold, has_text, normalize_phrase, tokenize


class PreprocessingTest(unittest.TestCase):
    def test_fold_removes_vietnamese_diacritics_and_case(self) -> None:
        self.assertEqual(fold("Hà Nội"), "ha noi")
        self.assertEqual(fold("ĐẠI HỌC BÁCH KHOA"), "dai hoc bach khoa")

    def test_tokenize_removes_punctuation_and_stopwords(self) -> None:
        self.assertEqual(
            tokenize("Dạy học cho trẻ em!"),
            ["day", "hoc", "tre", "em"],
        )

    def test_tokenize_can_keep_stopwords(self) -> None:
        self.assertIn("cho", tokenize("cho trẻ em", remove_stopwords=False))

    def test_normalize_phrase_is_stable_for_locations(self) -> None:
        self.assertEqual(
            normalize_phrase("  TP. Hồ Chí Minh "),
            "tp ho chi minh",
        )
        self.assertEqual(
            normalize_phrase("Hà Nội"),
            normalize_phrase("ha noi"),
        )

    def test_has_text_ignores_stopwords_only(self) -> None:
        self.assertFalse(has_text("và của cho"))
        self.assertTrue(has_text("giáo dục"))

    def test_empty_input(self) -> None:
        self.assertEqual(tokenize(""), [])
        self.assertEqual(normalize_phrase(""), "")
        self.assertEqual(fold(""), "")


if __name__ == "__main__":
    unittest.main()
