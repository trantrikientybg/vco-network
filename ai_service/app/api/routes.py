"""HTTP routes for the recommendation service."""

from __future__ import annotations

from fastapi import APIRouter

from app.config import EMBEDDING_MODEL, MODEL_VERSION, SERVICE_NAME, SERVICE_VERSION
from app.schemas import (
    RecommendationOut,
    RecommendationRequest,
    RecommendationResponse,
    ScoreComponentsOut,
)
from app.services.ranking import RecommendationEngine

router = APIRouter()

_engine = RecommendationEngine()


@router.get("/health", tags=["ops"])
def health() -> dict[str, str]:
    """Liveness/readiness probe with the active model identifiers."""

    return {
        "status": "ok",
        "service": SERVICE_NAME,
        "service_version": SERVICE_VERSION,
        "model_version": MODEL_VERSION,
        "embedding_model": EMBEDDING_MODEL,
    }


@router.post(
    "/v1/recommendations",
    response_model=RecommendationResponse,
    tags=["recommendations"],
)
def recommend(payload: RecommendationRequest) -> RecommendationResponse:
    """Rank published opportunities for one volunteer profile."""

    batch = _engine.recommend(
        payload.profile.to_domain(),
        [opportunity.to_domain() for opportunity in payload.opportunities],
        limit=payload.limit,
        now=payload.now,
    )
    return RecommendationResponse(
        model_version=batch.model_version,
        generated_at=batch.generated_at,
        personalized=batch.personalized,
        results=[
            RecommendationOut(
                opportunity_id=result.opportunity_id,
                total_score=result.total_score,
                components=ScoreComponentsOut(**result.components),
                explanations=list(result.explanations),
            )
            for result in batch.results
        ],
    )
