"""Tests for filtering, ranking, scoring and the personalisation guard."""

from __future__ import annotations

import unittest
from datetime import datetime, timezone

from app.domain import MatchingWeights, Opportunity, VolunteerProfile
from app.services.ranking import RecommendationEngine, is_open, is_personalized
from tests.fixtures import NOW, education_profile, sample_opportunities


class MatchingWeightsTest(unittest.TestCase):
    def test_default_weights_sum_to_one(self) -> None:
        self.assertAlmostEqual(sum(MatchingWeights().as_dict().values()), 1.0)

    def test_weights_must_sum_to_one(self) -> None:
        with self.assertRaises(ValueError):
            MatchingWeights(semantic=0.5)

    def test_weights_must_be_non_negative(self) -> None:
        with self.assertRaises(ValueError):
            MatchingWeights(
                semantic=0.5,
                skill=0.25,
                category=0.15,
                location=0.1,
                time=0.1,
                format=-0.1,
            )


class EligibilityTest(unittest.TestCase):
    def test_only_published_and_open_opportunities_are_eligible(self) -> None:
        opportunities = {item.id: item for item in sample_opportunities()}
        self.assertTrue(is_open(opportunities["edu"], NOW))
        self.assertFalse(is_open(opportunities["expired"], NOW))
        self.assertFalse(is_open(opportunities["pending"], NOW))

    def test_opportunity_without_end_time_is_eligible(self) -> None:
        post = Opportunity(id="open-ended", title="Mở", status="published")
        self.assertTrue(is_open(post, NOW))


class PersonalizationTest(unittest.TestCase):
    def test_empty_profile_is_not_personalized(self) -> None:
        self.assertFalse(is_personalized(VolunteerProfile()))

    def test_any_profile_signal_enables_personalization(self) -> None:
        self.assertTrue(is_personalized(education_profile()))


class RankingTest(unittest.TestCase):
    def setUp(self) -> None:
        self.engine = RecommendationEngine()
        self.profile = education_profile()
        self.opportunities = sample_opportunities()

    def test_education_profile_ranks_education_first(self) -> None:
        batch = self.engine.recommend(
            self.profile, self.opportunities, now=NOW
        )
        self.assertTrue(batch.personalized)
        self.assertEqual(batch.results[0].opportunity_id, "edu")

    def test_closed_and_pending_opportunities_are_filtered(self) -> None:
        batch = self.engine.recommend(
            self.profile, self.opportunities, now=NOW
        )
        ids = {result.opportunity_id for result in batch.results}
        self.assertNotIn("expired", ids)
        self.assertNotIn("pending", ids)

    def test_scores_are_bounded_and_explainable(self) -> None:
        batch = self.engine.recommend(
            self.profile, self.opportunities, now=NOW
        )
        for result in batch.results:
            self.assertGreaterEqual(result.total_score, 0.0)
            self.assertLessEqual(result.total_score, 100.0)
            self.assertTrue(result.explanations)
            self.assertEqual(
                set(result.components),
                {"semantic", "skill", "category", "location", "time", "format"},
            )

    def test_limit_is_applied_after_ranking(self) -> None:
        batch = self.engine.recommend(
            self.profile, self.opportunities, limit=1, now=NOW
        )
        self.assertEqual(len(batch.results), 1)
        self.assertEqual(batch.results[0].opportunity_id, "edu")

    def test_limit_must_be_positive(self) -> None:
        with self.assertRaises(ValueError):
            self.engine.recommend(self.profile, self.opportunities, limit=0, now=NOW)

    def test_empty_profile_uses_soonest_first_and_no_explanations(self) -> None:
        batch = self.engine.recommend(
            VolunteerProfile(), self.opportunities, now=NOW
        )
        self.assertFalse(batch.personalized)
        self.assertEqual(
            [result.opportunity_id for result in batch.results],
            ["design", "edu", "env"],
        )
        for result in batch.results:
            self.assertEqual(result.explanations, ())

    def test_naive_now_is_supported(self) -> None:
        batch = self.engine.recommend(
            self.profile,
            self.opportunities,
            now=datetime(2026, 12, 13, 9, 0),
        )
        self.assertEqual(batch.generated_at.tzinfo, timezone.utc)

    def test_previous_experience_does_not_leak_into_ranking(self) -> None:
        """Same profile + same candidates must be deterministic."""

        first = self.engine.recommend(self.profile, self.opportunities, now=NOW)
        second = self.engine.recommend(self.profile, self.opportunities, now=NOW)
        self.assertEqual(first.results, second.results)


if __name__ == "__main__":
    unittest.main()
