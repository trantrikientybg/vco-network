"""Tests for the individual matching components and explanations."""

from __future__ import annotations

import unittest
from datetime import datetime, timezone

from app.domain import Opportunity, VolunteerProfile
from app.services.embedding import HashingEmbedder
from app.services.matching import (
    category_score,
    component_scores,
    explain,
    format_score,
    location_score,
    semantic_score,
    skill_score,
    time_score,
)

EMBEDDER = HashingEmbedder()


def profile(**overrides) -> VolunteerProfile:
    values = {
        "bio": "",
        "location": "",
        "skills": (),
        "interests": (),
        "availability": (),
        "participation_format": "any",
    }
    values.update(overrides)
    return VolunteerProfile(**values)


def opportunity(**overrides) -> Opportunity:
    values = {
        "id": "o-1",
        "title": "Hoạt động tình nguyện",
        "description": "",
        "category": "",
        "location": "",
        "required_skills": (),
        "participation_format": "onsite",
        "start_time": datetime(2027, 1, 9, 9, 0, tzinfo=timezone.utc),
        "end_time": datetime(2027, 1, 9, 11, 0, tzinfo=timezone.utc),
    }
    values.update(overrides)
    return Opportunity(**values)


class SkillScoreTest(unittest.TestCase):
    def test_matching_all_required_skills_scores_one(self) -> None:
        volunteer = profile(skills=("Thiết kế", "Truyền thông"))
        post = opportunity(required_skills=("Thiết kế", "Truyền thông"))
        self.assertEqual(skill_score(volunteer, post), 1.0)

    def test_partial_match_is_proportional(self) -> None:
        volunteer = profile(skills=("Thiết kế",))
        post = opportunity(required_skills=("Thiết kế", "Lập trình"))
        self.assertEqual(skill_score(volunteer, post), 0.5)

    def test_missing_skill_scores_zero(self) -> None:
        volunteer = profile(skills=("Nấu ăn",))
        post = opportunity(required_skills=("Thiết kế",))
        self.assertEqual(skill_score(volunteer, post), 0.0)

    def test_no_required_skills_is_neutral(self) -> None:
        self.assertEqual(
            skill_score(profile(skills=("Thiết kế",)), opportunity()),
            0.5,
        )

    def test_skill_containment_matches(self) -> None:
        volunteer = profile(skills=("Lập trình web",))
        post = opportunity(required_skills=("Lập trình",))
        self.assertEqual(skill_score(volunteer, post), 1.0)

    def test_diacritics_and_case_are_ignored(self) -> None:
        volunteer = profile(skills=("thiet ke",))
        post = opportunity(required_skills=("Thiết kế",))
        self.assertEqual(skill_score(volunteer, post), 1.0)


class CategoryAndLocationTest(unittest.TestCase):
    def test_category_match_and_mismatch(self) -> None:
        volunteer = profile(interests=("Giáo dục",))
        self.assertEqual(
            category_score(volunteer, opportunity(category="Giáo dục")), 1.0
        )
        self.assertEqual(
            category_score(volunteer, opportunity(category="Môi trường")), 0.0
        )

    def test_missing_category_data_is_neutral(self) -> None:
        self.assertEqual(category_score(profile(), opportunity(category="Giáo dục")), 0.5)
        self.assertEqual(category_score(profile(interests=("Giáo dục",)), opportunity()), 0.5)

    def test_location_equality_and_containment(self) -> None:
        volunteer = profile(location="Hà Nội")
        self.assertEqual(
            location_score(volunteer, opportunity(location="ha noi")), 1.0
        )
        self.assertEqual(
            location_score(volunteer, opportunity(location="Hà Nội, Việt Nam")),
            0.85,
        )
        self.assertEqual(
            location_score(volunteer, opportunity(location="Đà Nẵng")), 0.0
        )

    def test_online_opportunity_ignores_location(self) -> None:
        volunteer = profile(location="Hà Nội")
        post = opportunity(location="Đà Nẵng", participation_format="online")
        self.assertEqual(location_score(volunteer, post), 1.0)


class TimeAndFormatTest(unittest.TestCase):
    def test_time_matches_available_weekday(self) -> None:
        volunteer = profile(availability=(6, 7))  # Saturday, Sunday
        saturday = opportunity(
            start_time=datetime(2027, 1, 9, 9, 0, tzinfo=timezone.utc)
        )
        wednesday = opportunity(
            start_time=datetime(2027, 1, 6, 9, 0, tzinfo=timezone.utc)
        )
        self.assertEqual(time_score(volunteer, saturday), 1.0)
        self.assertEqual(time_score(volunteer, wednesday), 0.0)

    def test_missing_availability_is_neutral(self) -> None:
        self.assertEqual(time_score(profile(), opportunity()), 0.5)

    def test_format_exact_hybrid_and_mismatch(self) -> None:
        self.assertEqual(
            format_score(profile(participation_format="onsite"), opportunity()),
            1.0,
        )
        self.assertEqual(
            format_score(
                profile(participation_format="hybrid"), opportunity()
            ),
            0.8,
        )
        self.assertEqual(
            format_score(
                profile(participation_format="online"), opportunity()
            ),
            0.0,
        )
        self.assertEqual(
            format_score(profile(), opportunity()),
            0.5,
        )


class SemanticAndExplanationTest(unittest.TestCase):
    def test_semantic_requires_text(self) -> None:
        self.assertEqual(
            semantic_score(profile(), opportunity(title=""), EMBEDDER), 0.0
        )

    def test_semantic_similar_for_related_text(self) -> None:
        volunteer = profile(bio="Mình thích dạy học cho trẻ em")
        post = opportunity(
            title="Hỗ trợ học tập cho học sinh",
            description="Dạy học cho trẻ em có hoàn cảnh khó khăn",
        )
        self.assertGreater(semantic_score(volunteer, post, EMBEDDER), 0.0)
        self.assertLessEqual(semantic_score(volunteer, post, EMBEDDER), 1.0)

    def test_explanations_only_use_available_evidence(self) -> None:
        volunteer = profile(interests=("Giáo dục",))
        post = opportunity(category="Giáo dục", title="Lớp học vẽ")
        components = component_scores(volunteer, post, EMBEDDER)
        reasons = explain(volunteer, post, components)
        self.assertTrue(any("Giáo dục" in reason for reason in reasons))
        self.assertFalse(any("Kỹ năng" in reason for reason in reasons))
        self.assertFalse(any("Địa điểm" in reason for reason in reasons))
        self.assertFalse(any("Thời gian" in reason for reason in reasons))
        self.assertFalse(any("Hình thức" in reason for reason in reasons))

    def test_online_explanation_is_accurate(self) -> None:
        volunteer = profile(location="Hà Nội")
        post = opportunity(
            location="Đà Nẵng",
            participation_format="online",
            title="Thiết kế online",
        )
        components = component_scores(volunteer, post, EMBEDDER)
        reasons = explain(volunteer, post, components)
        self.assertTrue(any("trực tuyến" in reason for reason in reasons))

    def test_components_stay_within_bounds(self) -> None:
        components = component_scores(profile(), opportunity(), EMBEDDER)
        self.assertEqual(
            set(components),
            {"semantic", "skill", "category", "location", "time", "format"},
        )
        for value in components.values():
            self.assertGreaterEqual(value, 0.0)
            self.assertLessEqual(value, 1.0)


if __name__ == "__main__":
    unittest.main()
