# Volunteer Connect AI Service

Stateless recommendation service for the Volunteer Connect MVP. It scores and
ranks volunteer opportunities for a volunteer profile and returns explainable
component scores. It does **not** generate content and has no database access.

- Full system design: [`docs/ARCHITECTURE.md`](../docs/ARCHITECTURE.md)
- Product requirements: [`OVERVIEW.md`](../OVERVIEW.md)
- API docs: `/docs` (OpenAPI) when the service is running

## What is implemented

- Vietnamese-aware text normalisation (case, diacritics, punctuation,
  stop words).
- Deterministic signed-hashing embeddings and cosine similarity.
- Hybrid score: semantic, skills, category, location, time and participation
  format, using the weights from the specification.
- Mandatory filters for `published` and non-expired opportunities.
- Personalisation guard: an empty profile is flagged as not personalised,
  ordered by soonest start time, and receives no personal explanations.
- Explanations built only from evidence present in the data.
- FastAPI transport with validation and health endpoint.

## Layout

```text
app/
├── config.py          Versions, limits, CORS configuration
├── domain.py          Framework-free dataclasses and weights
├── schemas.py         Pydantic HTTP schemas
├── api/routes.py      /health and /v1/recommendations
├── services/
│   ├── preprocessing.py   Fold, tokenise, normalise
│   ├── embedding.py       Hashing embedder + cosine
│   ├── matching.py        Component scores + explanations
│   └── ranking.py         Eligibility, ranking, top-N
└── main.py            ASGI app + CORS
tests/                 unittest suite (52 tests)
```

## Quick start

Requires Python 3.10+.

```bash
cd ai_service
python -m venv .venv
# Windows: .venv\Scripts\activate
# macOS/Linux: source .venv/bin/activate
python -m pip install -r requirements-dev.txt
python -m uvicorn app.main:app --reload --port 8000
```

Open <http://127.0.0.1:8000/docs> for the interactive API.

### Test

```bash
cd ai_service
python -m unittest discover -s tests -v
```

The API tests need `requirements-dev.txt` (they use FastAPI's `TestClient`).
Core scoring tests need no third-party packages.

## Example request

```bash
curl -X POST http://127.0.0.1:8000/v1/recommendations \
  -H "Content-Type: application/json" \
  -d '{
    "profile": {
      "bio": "Mình thích dạy học cho trẻ em.",
      "location": "Hà Nội",
      "skills": ["Ngoại ngữ", "Giảng dạy"],
      "interests": ["Giáo dục"],
      "availability": [6, 7],
      "participation_format": "onsite"
    },
    "opportunities": [
      {
        "id": "opp-1",
        "title": "Dạy tiếng Anh cho trẻ em",
        "description": "Buổi học cuối tuần cho các em nhỏ.",
        "category": "Giáo dục",
        "location": "Hà Nội",
        "required_skills": ["Ngoại ngữ"],
        "participation_format": "onsite",
        "start_time": "2027-01-09T09:00:00Z",
        "end_time": "2027-01-09T11:00:00Z",
        "status": "published"
      }
    ],
    "limit": 10
  }'
```

The response contains `total_score`, the six component scores and a list of
`explanations`. See the architecture document for the full contract.

## Scoring

```text
Score = 100 × (
    0.30 semantic + 0.25 skill + 0.15 category +
    0.10 location + 0.10 time + 0.10 format
)
```

Missing optional profile data is scored neutrally (0.5), not as a mismatch.
Missing text yields a semantic score of 0. Weights are validated to sum to 1.0
and are versioned as `hybrid-hashing-v1`. Change the version whenever weights or
component definitions change.

## Embedding upgrade path

`TextEmbedder` in `app/services/embedding.py` is the seam for a real model.
The baseline (`hashing-blake2b-512-v1`) avoids downloads and keeps tests
deterministic. To move to a Vietnamese/multilingual sentence-transformer,
implement the same interface, precompute opportunity vectors, persist them in
`opportunity_embeddings` (`pgvector`) if needed, and bump `MODEL_VERSION`.

## Deployment

```bash
docker build -t vco-ai-service .
docker run --rm -p 8000:8000 \
  -e AI_CORS_ORIGINS=https://app.example.com \
  vco-ai-service
```

`GET /health` is the probe. The service is stateless, so it can scale
horizontally. Put it behind HTTPS and a rate-limiting gateway; restrict CORS in
production with `AI_CORS_ORIGINS` (comma-separated). Do not give it Supabase
credentials.

## Known limitations

- Hashing embeddings capture lexical overlap, not deep semantics. Paraphrases
  that share no tokens will be under-scored until a real embedding model lands.
- Time matching uses weekday availability only; it does not yet model hourly
  windows, recurring schedules or travel time.
- Skill matching is phrase-based (with containment), not a skill taxonomy.
- Category classification and duplicate detection are specified in
  `OVERVIEW.md` but not part of this initial service.
- Recommendations are computed on demand; persistence and offline evaluation
  metrics are future work.
