"""Pydantic request/response schemas for the HTTP API.

These models are transport concerns only; they convert to the framework-free
domain dataclasses before scoring.
"""

from __future__ import annotations

from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field, field_validator

from app.config import DEFAULT_TOP_N, MAX_OPPORTUNITIES, MAX_TOP_N
from app.domain import Opportunity, VolunteerProfile


class ProfileIn(BaseModel):
    model_config = ConfigDict(extra="ignore")

    user_id: str = Field(default="", max_length=128)
    display_name: str = Field(default="", max_length=200)
    bio: str = Field(default="", max_length=4000)
    location: str = Field(default="", max_length=200)
    skills: list[str] = Field(default_factory=list, max_length=50)
    interests: list[str] = Field(default_factory=list, max_length=50)
    availability: list[int] = Field(default_factory=list, max_length=7)
    participation_format: str = Field(default="any", max_length=32)

    @field_validator("availability")
    @classmethod
    def _validate_availability(cls, value: list[int]) -> list[int]:
        invalid = [day for day in value if day < 1 or day > 7]
        if invalid:
            raise ValueError("availability must use ISO weekdays 1..7")
        return list(dict.fromkeys(value))

    def to_domain(self) -> VolunteerProfile:
        return VolunteerProfile(
            user_id=self.user_id,
            display_name=self.display_name,
            bio=self.bio,
            location=self.location,
            skills=tuple(self.skills),
            interests=tuple(self.interests),
            availability=tuple(self.availability),
            participation_format=self.participation_format,
        )


class OpportunityIn(BaseModel):
    model_config = ConfigDict(extra="ignore")

    id: str = Field(min_length=1, max_length=128)
    title: str = Field(min_length=1, max_length=300)
    description: str = Field(default="", max_length=20000)
    category: str = Field(default="", max_length=120)
    location: str = Field(default="", max_length=200)
    required_skills: list[str] = Field(default_factory=list, max_length=50)
    participation_format: str = Field(default="onsite", max_length=32)
    start_time: datetime | None = None
    end_time: datetime | None = None
    status: str = Field(default="published", max_length=32)

    def to_domain(self) -> Opportunity:
        return Opportunity(
            id=self.id,
            title=self.title,
            description=self.description,
            category=self.category,
            location=self.location,
            required_skills=tuple(self.required_skills),
            participation_format=self.participation_format,
            start_time=self.start_time,
            end_time=self.end_time,
            status=self.status,
        )


class RecommendationRequest(BaseModel):
    model_config = ConfigDict(extra="ignore")

    profile: ProfileIn
    opportunities: list[OpportunityIn] = Field(
        min_length=0, max_length=MAX_OPPORTUNITIES
    )
    limit: int = Field(default=DEFAULT_TOP_N, ge=1, le=MAX_TOP_N)
    now: datetime | None = Field(
        default=None,
        description="Optional clock override for reproducible evaluations.",
    )


class ScoreComponentsOut(BaseModel):
    semantic: float
    skill: float
    category: float
    location: float
    time: float
    format: float


class RecommendationOut(BaseModel):
    opportunity_id: str
    total_score: float = Field(ge=0, le=100)
    components: ScoreComponentsOut
    explanations: list[str]


class RecommendationResponse(BaseModel):
    model_version: str
    generated_at: datetime
    personalized: bool
    results: list[RecommendationOut]
