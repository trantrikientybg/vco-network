"""Text normalisation shared by the embedding and matching components."""

from __future__ import annotations

import re
import unicodedata

# Small Vietnamese stop-word list. We only remove words that carry no signal for
# similarity; domain words such as "học", "trẻ" or "môi trường" are preserved.
_STOPWORDS = frozenset(
    {
        "va",
        "cua",
        "cho",
        "voi",
        "cac",
        "nhung",
        "mot",
        "la",
        "co",
        "duoc",
        "trong",
        "de",
        "khi",
        "tu",
        "ve",
        "tai",
        "tren",
        "se",
        "da",
        "dang",
        "nay",
        "do",
        "hoac",
        "thi",
        "cung",
        "nhu",
        "boi",
        "vi",
        "nen",
        "ra",
        "vao",
        "len",
        "xuong",
        "nhieu",
        "rat",
        "qua",
        "toi",
        "ban",
        "chung",
    }
)

_WORD_RE = re.compile(r"[a-z0-9]+")


def fold(value: str) -> str:
    """Case-fold and remove Vietnamese diacritics.

    Users and organisations type the same place with and without accents
    ("Hà Nội" vs "ha noi"), so comparison happens on the folded form.
    """

    decomposed = unicodedata.normalize("NFD", value)
    without_marks = "".join(
        char for char in decomposed if unicodedata.category(char) != "Mn"
    )
    # đ/Đ is not a combining mark and needs an explicit mapping.
    without_marks = without_marks.replace("đ", "d").replace("Đ", "D")
    return unicodedata.normalize("NFC", without_marks).casefold().strip()


def tokenize(value: str, *, remove_stopwords: bool = True) -> list[str]:
    """Split folded text into alphanumeric tokens."""

    tokens = _WORD_RE.findall(fold(value))
    if remove_stopwords:
        return [token for token in tokens if token not in _STOPWORDS]
    return tokens


def normalize_phrase(value: str) -> str:
    """Return a stable key for a short phrase such as a skill or category."""

    return " ".join(tokenize(value))


def has_text(value: str) -> bool:
    """Whether a value contains at least one meaningful token."""

    return bool(tokenize(value))
