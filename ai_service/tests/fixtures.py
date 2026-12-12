"""Shared fixtures for AI service tests."""

from __future__ import annotations

from datetime import datetime, timezone

from app.domain import Opportunity, VolunteerProfile

NOW = datetime(2026, 12, 13, 9, 0, tzinfo=timezone.utc)


def education_profile() -> VolunteerProfile:
    return VolunteerProfile(
        user_id="u-1",
        display_name="Minh Anh",
        bio="Mình thích dạy học cho trẻ em và các hoạt động cộng đồng.",
        location="Hà Nội",
        skills=("Ngoại ngữ", "Giảng dạy"),
        interests=("Giáo dục",),
        availability=(6, 7),  # Saturday, Sunday
        participation_format="onsite",
    )


def sample_opportunities() -> list[Opportunity]:
    return [
        Opportunity(
            id="edu",
            title="Dạy tiếng Anh cho trẻ em",
            description="Đồng hành cùng các em nhỏ trong buổi học cuối tuần.",
            category="Giáo dục",
            location="Hà Nội",
            required_skills=("Ngoại ngữ", "Giảng dạy"),
            participation_format="onsite",
            start_time=datetime(2027, 1, 9, 9, 0, tzinfo=timezone.utc),  # Sat
            end_time=datetime(2027, 1, 9, 11, 0, tzinfo=timezone.utc),
        ),
        Opportunity(
            id="env",
            title="Dọn rác ven sông",
            description="Nhặt rác và trồng cây xanh ven sông.",
            category="Môi trường",
            location="TP. Hồ Chí Minh",
            required_skills=("Làm việc nhóm",),
            participation_format="onsite",
            start_time=datetime(2027, 1, 10, 7, 30, tzinfo=timezone.utc),  # Sun
            end_time=datetime(2027, 1, 10, 11, 30, tzinfo=timezone.utc),
        ),
        Opportunity(
            id="design",
            title="Thiết kế poster truyền thông",
            description="Thiết kế ấn phẩm cho chiến dịch cộng đồng.",
            category="Sự kiện",
            location="Hà Nội",
            required_skills=("Thiết kế",),
            participation_format="online",
            start_time=datetime(2027, 1, 6, 14, 0, tzinfo=timezone.utc),  # Wed
            end_time=datetime(2027, 1, 6, 16, 0, tzinfo=timezone.utc),
        ),
        Opportunity(
            id="expired",
            title="Hoạt động đã kết thúc",
            category="Giáo dục",
            location="Hà Nội",
            required_skills=("Giảng dạy",),
            start_time=datetime(2026, 1, 1, 8, 0, tzinfo=timezone.utc),
            end_time=datetime(2026, 1, 1, 12, 0, tzinfo=timezone.utc),
        ),
        Opportunity(
            id="pending",
            title="Bài đang chờ duyệt",
            category="Giáo dục",
            location="Hà Nội",
            required_skills=("Giảng dạy",),
            status="pending",
            start_time=datetime(2027, 2, 1, 8, 0, tzinfo=timezone.utc),
            end_time=datetime(2027, 2, 1, 12, 0, tzinfo=timezone.utc),
        ),
    ]
