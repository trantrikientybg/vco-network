"""ASGI entry point for the Volunteer Connect AI service."""

from __future__ import annotations

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.routes import router
from app.config import SERVICE_NAME, SERVICE_VERSION, cors_origins

app = FastAPI(
    title="Volunteer Connect AI Service",
    description=(
        "Explainable hybrid matching for volunteer opportunities. "
        "The service returns scores, labels and rankings; it never generates "
        "user-facing content."
    ),
    version=SERVICE_VERSION,
)

_origins = cors_origins()
app.add_middleware(
    CORSMiddleware,
    allow_origins=_origins,
    allow_credentials=False,
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)

app.include_router(router)


@app.get("/", include_in_schema=False)
def root() -> dict[str, str]:
    return {"service": SERVICE_NAME, "docs": "/docs"}
