"""Component scores and explanations for the hybrid matcher.

Scoring rules mirror the specification in OVERVIEW.md:

    Score = 100 * (0.30*S_sem + 0.25*S_skill + 0.15*S_category
                   + 0.10*S_location + 0.10*S_time + 0.10*S_format)

Every component is in [0, 1]. When the profile or opportunity does not provide
the data needed for a component, that component returns the neutral value 0.5
for optional attributes (skills, category, location, time, format). The
semantic component returns 0.0 when there is no text to compare, because
absence of text is not evidence of similarity.
"""

from __future__ import annotations

from app.domain import (
    FORMAT_ANY,
    FORMAT_HYBRID,
    FORMAT_ONLINE,
    Opportunity,
    VolunteerProfile,
)
from app.services.embedding import TextEmbedder, cosine_similarity
from app.services.preprocessing import normalize_phrase, tokenize

NEUTRAL = 0.5
EXPLAINED_COMPONENT_THRESHOLD = 0.75
SEMANTIC_EXPLANATION_THRESHOLD = 0.35
MAX_EXPLAINED_SKILLS = 3


def normalize_format(value: str) -> str:
    """Map free-form format labels to the canonical set."""

    folded = value.strip().casefold()
    if folded in {"", "any", "tat ca", "tất cả"}:
        return FORMAT_ANY
    if folded in {"online", "remote", "truc tuyen", "trực tuyến"}:
        return FORMAT_ONLINE
    if folded in {"hybrid", "ket hop", "kết hợp"}:
        return FORMAT_HYBRID
    if folded in {"onsite", "offline", "in-person", "truc tiep", "trực tiếp"}:
        return "onsite"
    return folded


def profile_text(profile: VolunteerProfile) -> str:
    return " ".join(
        [profile.bio, *profile.interests, *profile.skills, profile.location]
    )


def opportunity_text(opportunity: Opportunity) -> str:
    return " ".join(
        [
            opportunity.title,
            opportunity.description,
            opportunity.category,
            *opportunity.required_skills,
        ]
    )


def semantic_score(
    profile: VolunteerProfile,
    opportunity: Opportunity,
    embedder: TextEmbedder,
) -> float:
    left = profile_text(profile)
    right = opportunity_text(opportunity)
    if not tokenize(left) or not tokenize(right):
        return 0.0
    similarity = cosine_similarity(embedder.embed(left), embedder.embed(right))
    # Content-based relevance is only meaningful in the positive range.
    return max(0.0, min(1.0, similarity))


def _skill_key(value: str) -> str:
    return normalize_phrase(value)


def _skill_matches(required: str, offered: str) -> bool:
    if not required or not offered:
        return False
    return required == offered or required in offered or offered in required


def skill_score(profile: VolunteerProfile, opportunity: Opportunity) -> float:
    required = list(
        dict.fromkeys(
            _skill_key(skill)
            for skill in opportunity.required_skills
            if _skill_key(skill)
        )
    )
    if not required:
        return NEUTRAL
    offered = [
        _skill_key(skill) for skill in profile.skills if _skill_key(skill)
    ]
    matched = sum(
        1 for requirement in required if any(
            _skill_matches(requirement, skill) for skill in offered
        )
    )
    return matched / len(required)


def category_score(profile: VolunteerProfile, opportunity: Opportunity) -> float:
    category = normalize_phrase(opportunity.category)
    interests = {
        normalize_phrase(interest)
        for interest in profile.interests
        if normalize_phrase(interest)
    }
    if not category or not interests:
        return NEUTRAL
    return 1.0 if category in interests else 0.0


def location_score(
    profile: VolunteerProfile, opportunity: Opportunity
) -> float:
    if normalize_format(opportunity.participation_format) == FORMAT_ONLINE:
        return 1.0
    profile_location = normalize_phrase(profile.location)
    opportunity_location = normalize_phrase(opportunity.location)
    if not profile_location or not opportunity_location:
        return NEUTRAL
    if profile_location == opportunity_location:
        return 1.0
    if (
        profile_location in opportunity_location
        or opportunity_location in profile_location
    ):
        return 0.85
    return 0.0


def time_score(profile: VolunteerProfile, opportunity: Opportunity) -> float:
    availability = {day for day in profile.availability if 1 <= day <= 7}
    if not availability or opportunity.start_time is None:
        return NEUTRAL
    return 1.0 if opportunity.start_time.isoweekday() in availability else 0.0


def format_score(profile: VolunteerProfile, opportunity: Opportunity) -> float:
    profile_format = normalize_format(profile.participation_format)
    opportunity_format = normalize_format(opportunity.participation_format)
    if profile_format == FORMAT_ANY or opportunity_format == FORMAT_ANY:
        return NEUTRAL
    if profile_format == opportunity_format:
        return 1.0
    if FORMAT_HYBRID in {profile_format, opportunity_format}:
        return 0.8
    return 0.0


def component_scores(
    profile: VolunteerProfile,
    opportunity: Opportunity,
    embedder: TextEmbedder,
) -> dict[str, float]:
    return {
        "semantic": round(semantic_score(profile, opportunity, embedder), 4),
        "skill": round(skill_score(profile, opportunity), 4),
        "category": round(category_score(profile, opportunity), 4),
        "location": round(location_score(profile, opportunity), 4),
        "time": round(time_score(profile, opportunity), 4),
        "format": round(format_score(profile, opportunity), 4),
    }


def _matched_skills(
    profile: VolunteerProfile, opportunity: Opportunity
) -> list[str]:
    offered = [
        _skill_key(skill) for skill in profile.skills if _skill_key(skill)
    ]
    matched: list[str] = []
    for skill in opportunity.required_skills:
        key = _skill_key(skill)
        if key and any(_skill_matches(key, entry) for entry in offered):
            matched.append(skill.strip())
    return list(dict.fromkeys(matched))


def explain(
    profile: VolunteerProfile,
    opportunity: Opportunity,
    components: dict[str, float],
) -> tuple[str, ...]:
    """Build explanations only from evidence that exists in the data.

    Neutral defaults (0.5) are never turned into a reason. The UI can therefore
    display this list without implying that an absent field was considered.
    """

    reasons: list[str] = []

    if (
        components["semantic"] >= SEMANTIC_EXPLANATION_THRESHOLD
        and tokenize(profile_text(profile))
        and tokenize(opportunity_text(opportunity))
    ):
        reasons.append("Nội dung hoạt động tương đồng với hồ sơ của bạn.")

    matched = _matched_skills(profile, opportunity)
    if matched and components["skill"] >= EXPLAINED_COMPONENT_THRESHOLD:
        shown = ", ".join(matched[:MAX_EXPLAINED_SKILLS])
        suffix = "..." if len(matched) > MAX_EXPLAINED_SKILLS else ""
        reasons.append(f"Kỹ năng phù hợp: {shown}{suffix}.")

    if components["category"] >= EXPLAINED_COMPONENT_THRESHOLD:
        reasons.append(f"Cùng lĩnh vực quan tâm: {opportunity.category.strip()}.")

    if components["location"] >= EXPLAINED_COMPONENT_THRESHOLD:
        if normalize_format(opportunity.participation_format) == FORMAT_ONLINE:
            reasons.append("Hoạt động trực tuyến, không phụ thuộc địa điểm.")
        elif opportunity.location.strip():
            reasons.append(f"Địa điểm phù hợp: {opportunity.location.strip()}.")

    if components["time"] >= EXPLAINED_COMPONENT_THRESHOLD:
        reasons.append("Thời gian rảnh của bạn trùng với lịch hoạt động.")

    if components["format"] >= EXPLAINED_COMPONENT_THRESHOLD:
        reasons.append("Hình thức tham gia phù hợp.")

    return tuple(reasons)
