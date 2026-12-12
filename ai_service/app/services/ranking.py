"""Filtering, ranking and top-N selection for recommendations."""

from __future__ import annotations

from datetime import datetime, timezone

from app.config import MODEL_VERSION
from app.domain import (
    FORMAT_ANY,
    MatchingWeights,
    Opportunity,
    Recommendation,
    RecommendationBatch,
    VolunteerProfile,
)
from app.services.embedding import HashingEmbedder, TextEmbedder
from app.services.matching import (
    component_scores,
    explain,
    normalize_format,
)


def _as_utc(value: datetime) -> datetime:
    """Normalise naive datetimes to UTC so comparisons never raise."""

    if value.tzinfo is None:
        return value.replace(tzinfo=timezone.utc)
    return value.astimezone(timezone.utc)


def is_open(opportunity: Opportunity, now: datetime) -> bool:
    """Only published, non-expired opportunities are eligible."""

    if opportunity.status.strip().casefold() != "published":
        return False
    if opportunity.end_time is not None and _as_utc(opportunity.end_time) < now:
        return False
    return True


def is_personalized(profile: VolunteerProfile) -> bool:
    """Whether the profile contains at least one personalisation signal."""

    return bool(
        profile.bio.strip()
        or profile.location.strip()
        or profile.skills
        or profile.interests
        or profile.availability
        or normalize_format(profile.participation_format) != FORMAT_ANY
    )


class RecommendationEngine:
    """Hybrid content-based recommender.

    The engine is stateless apart from its configuration, so one instance can
    safely serve concurrent requests.
    """

    def __init__(
        self,
        *,
        weights: MatchingWeights | None = None,
        embedder: TextEmbedder | None = None,
        model_version: str = MODEL_VERSION,
    ) -> None:
        self.weights = weights or MatchingWeights()
        self.embedder = embedder or HashingEmbedder()
        self.model_version = model_version

    def score(
        self, profile: VolunteerProfile, opportunity: Opportunity
    ) -> Recommendation:
        components = component_scores(profile, opportunity, self.embedder)
        total = 100.0 * sum(
            weight * components[name]
            for name, weight in self.weights.as_dict().items()
        )
        return Recommendation(
            opportunity_id=opportunity.id,
            total_score=round(total, 2),
            components=components,
            explanations=explain(profile, opportunity, components),
        )

    def recommend(
        self,
        profile: VolunteerProfile,
        opportunities: list[Opportunity],
        *,
        limit: int = 10,
        now: datetime | None = None,
    ) -> RecommendationBatch:
        if limit < 1:
            raise ValueError("limit must be at least 1.")

        reference = _as_utc(now) if now is not None else datetime.now(timezone.utc)
        eligible = [
            opportunity
            for opportunity in opportunities
            if is_open(opportunity, reference)
        ]

        personalized = is_personalized(profile)
        scored = [self.score(profile, opportunity) for opportunity in eligible]
        if not personalized:
            # Without profile data there is no personal reason to show. The
            # generic "online" location bonus must not be presented as one.
            scored = [
                Recommendation(
                    opportunity_id=result.opportunity_id,
                    total_score=result.total_score,
                    components=result.components,
                )
                for result in scored
            ]

        if personalized:
            scored.sort(key=lambda item: (-item.total_score, item.opportunity_id))
        else:
            # Without profile signals the fair default is "soonest first".
            start_by_id = {
                opportunity.id: opportunity.start_time
                for opportunity in eligible
            }
            far_future = datetime.max.replace(tzinfo=timezone.utc)
            scored.sort(
                key=lambda item: (
                    start_by_id[item.opportunity_id] is None,
                    _as_utc(start_by_id[item.opportunity_id] or far_future),
                    item.opportunity_id,
                )
            )

        return RecommendationBatch(
            generated_at=reference,
            personalized=personalized,
            results=tuple(scored[:limit]),
            model_version=self.model_version,
        )
