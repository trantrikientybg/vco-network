"""HTTP contract tests for the FastAPI app."""

from __future__ import annotations

import unittest
from datetime import datetime, timezone

try:
    from fastapi.testclient import TestClient

    from app.main import app
except Exception:  # pragma: no cover - exercised only without dev extras
    TestClient = None
    app = None


def _payload(**overrides):
    payload = {
        "profile": {
            "user_id": "u-1",
            "display_name": "Minh Anh",
            "bio": "Mình thích dạy học cho trẻ em.",
            "location": "Hà Nội",
            "skills": ["Ngoại ngữ", "Giảng dạy"],
            "interests": ["Giáo dục"],
            "availability": [6, 7],
            "participation_format": "onsite",
        },
        "opportunities": [
            {
                "id": "edu",
                "title": "Dạy tiếng Anh cho trẻ em",
                "description": "Buổi học cuối tuần cho các em nhỏ.",
                "category": "Giáo dục",
                "location": "Hà Nội",
                "required_skills": ["Ngoại ngữ", "Giảng dạy"],
                "participation_format": "onsite",
                "start_time": "2027-01-09T09:00:00Z",
                "end_time": "2027-01-09T11:00:00Z",
                "status": "published",
            },
            {
                "id": "expired",
                "title": "Hoạt động cũ",
                "category": "Giáo dục",
                "location": "Hà Nội",
                "start_time": "2026-01-01T08:00:00Z",
                "end_time": "2026-01-01T12:00:00Z",
                "status": "published",
            },
        ],
        "limit": 5,
        "now": "2026-12-13T09:00:00Z",
    }
    payload.update(overrides)
    return payload


@unittest.skipIf(TestClient is None, "FastAPI test extras are not installed")
class ApiTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.client = TestClient(app)

    def test_health_reports_model_versions(self) -> None:
        response = self.client.get("/health")
        self.assertEqual(response.status_code, 200)
        body = response.json()
        self.assertEqual(body["status"], "ok")
        self.assertEqual(body["model_version"], "hybrid-hashing-v1")

    def test_recommendation_response_is_ranked_and_explainable(self) -> None:
        response = self.client.post("/v1/recommendations", json=_payload())
        self.assertEqual(response.status_code, 200)
        body = response.json()
        self.assertTrue(body["personalized"])
        self.assertEqual(body["model_version"], "hybrid-hashing-v1")
        self.assertEqual([item["opportunity_id"] for item in body["results"]], ["edu"])
        result = body["results"][0]
        self.assertGreater(result["total_score"], 0)
        self.assertTrue(result["explanations"])

    def test_expired_opportunities_are_filtered(self) -> None:
        payload = _payload(opportunities=[_payload()["opportunities"][1]])
        response = self.client.post("/v1/recommendations", json=payload)
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["results"], [])

    def test_empty_profile_is_flagged_as_not_personalized(self) -> None:
        payload = _payload(profile={})
        response = self.client.post("/v1/recommendations", json=payload)
        self.assertEqual(response.status_code, 200)
        self.assertFalse(response.json()["personalized"])

    def test_invalid_limit_is_rejected(self) -> None:
        response = self.client.post(
            "/v1/recommendations", json=_payload(limit=0)
        )
        self.assertEqual(response.status_code, 422)

    def test_invalid_availability_is_rejected(self) -> None:
        payload = _payload()
        payload["profile"]["availability"] = [9]
        response = self.client.post("/v1/recommendations", json=payload)
        self.assertEqual(response.status_code, 422)

    def test_missing_profile_is_rejected(self) -> None:
        response = self.client.post(
            "/v1/recommendations", json={"opportunities": []}
        )
        self.assertEqual(response.status_code, 422)


if __name__ == "__main__":
    unittest.main()
