"""Runtime configuration and version identifiers for the AI service."""

from __future__ import annotations

import os

SERVICE_NAME = "volunteer-connect-ai"
SERVICE_VERSION = "0.1.0"

# Version of the hybrid scoring pipeline. Bump when weights or component
# definitions change so stored recommendations can be traced to a model.
MODEL_VERSION = "hybrid-hashing-v1"
EMBEDDING_MODEL = "hashing-blake2b-512-v1"
EMBEDDING_DIMENSION = 512

DEFAULT_TOP_N = 10
MAX_TOP_N = 50
MAX_OPPORTUNITIES = 500


def cors_origins() -> list[str]:
    """Return allowed CORS origins.

    Local development defaults to ``*``. Production deployments should set
    ``AI_CORS_ORIGINS`` to a comma-separated allow-list.
    """

    raw = os.getenv("AI_CORS_ORIGINS", "*").strip()
    if not raw or raw == "*":
        return ["*"]
    return [origin.strip() for origin in raw.split(",") if origin.strip()]
