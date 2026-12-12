"""Framework-independent domain types for opportunity matching.

The domain layer deliberately avoids FastAPI/Pydantic so the ranking logic can
be tested in isolation and reused from batch jobs or a different transport.
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime
from typing import Mapping

FORMAT_ONSITE = "onsite"
FORMAT_ONLINE = "online"
FORMAT_HYBRID = "hybrid"
FORMAT_ANY = "any"


@dataclass(frozen=True)
class VolunteerProfile:
    """Minimal volunteer profile used for personalisation.

    ``availability`` contains ISO weekdays (Monday=1 ... Sunday=7). Empty
    collections mean "not provided" and are scored neutrally rather than as a
    mismatch.
    """

    user_id: str = ""
    display_name: str = ""
    bio: str = ""
    location: str = ""
    skills: tuple[str, ...] = ()
    interests: tuple[str, ...] = ()
    availability: tuple[int, ...] = ()
    participation_format: str = FORMAT_ANY


@dataclass(frozen=True)
class Opportunity:
    """A published volunteer opportunity."""

    id: str
    title: str
    description: str = ""
    category: str = ""
    location: str = ""
    required_skills: tuple[str, ...] = ()
    participation_format: str = FORMAT_ONSITE
    start_time: datetime | None = None
    end_time: datetime | None = None
    status: str = "published"


@dataclass(frozen=True)
class MatchingWeights:
    """Weights of the hybrid score. They must sum to 1.0."""

    semantic: float = 0.30
    skill: float = 0.25
    category: float = 0.15
    location: float = 0.10
    time: float = 0.10
    format: float = 0.10

    def __post_init__(self) -> None:
        values = self.as_dict().values()
        if any(value < 0 for value in values):
            raise ValueError("Matching weights must be non-negative.")
        if abs(sum(values) - 1.0) > 1e-6:
            raise ValueError("Matching weights must sum to 1.0.")

    def as_dict(self) -> dict[str, float]:
        return {
            "semantic": self.semantic,
            "skill": self.skill,
            "category": self.category,
            "location": self.location,
            "time": self.time,
            "format": self.format,
        }


@dataclass(frozen=True)
class Recommendation:
    """One ranked opportunity with its explainable score breakdown."""

    opportunity_id: str
    total_score: float
    components: Mapping[str, float]
    explanations: tuple[str, ...] = ()


@dataclass(frozen=True)
class RecommendationBatch:
    """Result of one recommendation request."""

    generated_at: datetime
    personalized: bool
    results: tuple[Recommendation, ...]
    model_version: str
