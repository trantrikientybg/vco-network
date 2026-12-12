# Volunteer Connect — Architecture

> Status: baseline architecture for the MVP. The Flutter client and Supabase
> flows are implemented; the Python AI recommendation service is initialized in
> [`ai_service/`](../ai_service) with a working, tested hybrid matcher. The
> Flutter client integration of that service is the next increment.

## 1. Goals and boundaries

Volunteer Connect is a cross-organisation discovery layer for volunteer
opportunities. It standardises opportunity data, helps volunteers find relevant
activities, and gives organisations and admins a moderation path.

**In scope (MVP)**

- Authentication, volunteer profiles, organisation profiles and verification.
- Opportunity discovery, search, filters, detail pages and external sign-up.
- Organisation submission, admin moderation and reports.
- Content-based recommendations with explainable component scores.
- Saving opportunities, likes and team-based voting.

**Out of scope**

- Social feed, direct messaging, payments or donation management.
- Automatic verification of volunteering hours.
- Generative AI that writes descriptions or chats with users.
- Using AI scores to judge a person's character or trustworthiness.

**Design principles**

- AI predicts, classifies and ranks; humans make the final decision.
- Every score must be traceable to data that actually exists.
- Discovery and filtering keep working when the AI service is unavailable.
- Collect the minimum personal data needed for a useful profile.
- Never ship a Supabase service-role key in the Flutter client.

## 2. System context

```mermaid
flowchart TB
    Guest[Guest / Volunteer]
    Org[Organisation representative]
    Admin[Admin]

    subgraph Client[Flutter application]
      UI[Screens and widgets]
      State[AppState / AppScope]
      Services[Service layer]
    end

    subgraph Supabase[Supabase platform]
      Auth[Supabase Auth]
      API[PostgREST API]
      DB[(PostgreSQL + RLS)]
      Storage[Storage]
    end

    subgraph AI[Python AI service]
      Pre[Preprocessing]
      Emb[Text embedding]
      Match[Hybrid matching]
      Rank[Filtering and ranking]
    end

    Guest --> UI
    Org --> UI
    Admin --> UI
    UI --> State
    State --> Services
    Services --> Auth
    Services --> API
    API --> DB
    Services --> Storage
    Services -. optional HTTP .-> Pre
    Pre --> Emb
    Emb --> Match
    Match --> Rank
```

The AI service is stateless and has no database credentials. It receives a
profile and candidate opportunities over HTTP and returns scores. This keeps
the service easy to test and prevents it from becoming a second source of
truth.

## 3. Repository layout

```text
.
├── lib/                     Flutter client
│   ├── core/
│   │   ├── config/          Environment (Supabase URL/anon key)
│   │   ├── state/           AppState, AppScope, auth/session orchestration
│   │   ├── theme/           Design tokens and shared styles
│   │   └── utils/           Pure helpers (content filter)
│   ├── models/              Activity, Organization, Team
│   ├── services/            Supabase gateways (auth, opportunity, org, team)
│   ├── screens/<feature>/   auth, home, activity, team, account, admin,
│   │                        organization
│   ├── widgets/             Reusable presentational widgets
│   └── main.dart            Bootstrap, shell and tab navigation
├── test/
│   ├── unit/                State, model and pure-logic tests
│   └── widget/              Screen-level widget tests
├── ai_service/              Python recommendation service
│   ├── app/
│   │   ├── config.py        Versions, limits, CORS configuration
│   │   ├── domain.py        Framework-free dataclasses and weights
│   │   ├── schemas.py       HTTP request/response models
│   │   ├── api/routes.py    FastAPI routes
│   │   ├── services/        preprocessing, embedding, matching, ranking
│   │   └── main.py          ASGI app
│   ├── tests/               unittest suite (API, ranking, scoring)
│   ├── requirements*.txt
│   └── Dockerfile
├── docs/                    Conventions and this architecture
└── OVERVIEW.md              Product specification and report outline
```

## 4. Flutter client architecture

### 4.1 Layers

| Layer | Responsibility | Examples |
| --- | --- | --- |
| Presentation | Render screens, handle input, navigate | `screens/**`, `widgets/**` |
| Application state | Session, cached lists, moderation queues, team state | `core/state/app_state.dart` |
| Data access | Supabase queries and mutations | `services/*_service.dart` |
| Domain models | Parse and normalise backend rows | `models/*.dart` |
| Pure logic | Filtering and formatting that can be unit tested | `filterActivities`, `content_filter.dart` |

`VolunteerApp` creates a single `AppState` (`ChangeNotifier`) and exposes it
through `AppScope` (`InheritedNotifier`). Widgets read it with
`AppScope.of(context)`, so writes notify the whole shell. Tests can inject a
pre-built state through `VolunteerApp(initialState: ...)`.

`AppState` has two constructors:

- `AppState.supabase()` wires the real services and listens to auth changes.
- `AppState.seeded()` loads deterministic demo data for offline development and
  tests.

This dual mode is intentional: tests and UI demos must not depend on a live
Supabase project.

### 4.2 Navigation and features

`main.dart` hosts a five-tab shell (Home, Explore, Team, Saved, Account) with a
responsive top navigation on wide screens. Moderation lives in a separate
`AdminPage` and is gated by `state.isAdmin`. The shell keeps tab state with an
`IndexedStack`.

### 4.3 Error and loading behaviour

Services translate Supabase/PostgREST errors into user-facing messages (for
example, duplicate reports become "Bạn đã báo cáo hoạt động này rồi.").
`AppState` exposes loading flags and keeps the last successful data available
when a refresh fails. Screens are expected to render explicit loading, empty
and error states.

## 5. Data and security model

### 5.1 Tables used by the client

| Table | Purpose |
| --- | --- |
| `users` | App profile mirror of `auth.users` (name, role, bio, skills) |
| `organizations` | Organisation profile and `verification_status` |
| `opportunities` | Opportunities with `status` (`pending`, `published`, `rejected`, `closed`, `expired`) |
| `categories` | Normalised category names |
| `saved_opportunities` | Volunteer bookmarks |
| `opportunity_likes` | Likes, unique per `(opportunity_id, user_id)` |
| `reports` | Violation reports with moderation status |
| `teams`, `team_members`, `team_plans`, `team_opportunity_votes` | Team collaboration and proposals |

The client selects opportunities through PostgREST with an embedded
`organizations(*)` relation. RLS is the authority for who may read or write a
row:

- Public queries must only return `published` opportunities.
- Owners can read and edit their own pending/rejected rows.
- Only admins can change moderation state or resolve reports.
- A user can modify only their own profile, likes, saves and reports.

The Flutter app uses only the anon/publishable key. Admin operations rely on
the authenticated user's role and database policies, not on a client-side
secret. Service-role operations, if ever needed, belong in a trusted backend and
must never be bundled into the app.

### 5.2 Opportunity lifecycle

```mermaid
stateDiagram-v2
    [*] --> pending: organisation submits
    pending --> published: admin approves
    pending --> rejected: admin rejects (reason)
    rejected --> pending: owner edits and resubmits
    published --> closed: owner/admin closes
    published --> expired: end_time passes
    closed --> [*]
    expired --> [*]
```

`Activity.effectiveStatus` additionally treats a published opportunity whose
`end_time` has passed as expired in the UI.

## 6. AI recommendation service

### 6.1 Responsibilities

The service owns four pure concerns:

1. Normalise volunteer and opportunity text (case, Vietnamese diacritics,
   punctuation, stop words).
2. Represent text as vectors and compute cosine similarity.
3. Compute structured component scores (skills, category, location, time,
   participation format).
4. Filter, weight, rank and explain the results.

It does **not** own authentication, persistence, or content generation.

### 6.2 Pipeline

```mermaid
flowchart LR
    A[Profile] --> B[Normalise]
    C[Candidates] --> D[Drop closed/expired/pending]
    D --> B
    B --> E[Semantic similarity]
    B --> F[Structured scores]
    E --> G[Weighted hybrid score]
    F --> G
    G --> H[Sort and top-N]
    H --> I[Scores + explanations]
```

### 6.3 Score definition

For volunteer `u` and opportunity `o`:

```text
Score(u, o) = 100 × (
    0.30 × S_semantic +
    0.25 × S_skill +
    0.15 × S_category +
    0.10 × S_location +
    0.10 × S_time +
    0.10 × S_format
)
```

Each component is in `[0, 1]`. Weights live in `MatchingWeights`, are validated
to sum to `1.0`, and are versioned through `MODEL_VERSION`.

| Component | Rule | Neutral value |
| --- | --- | --- |
| `semantic` | Cosine similarity of folded unigram/bigram hashing vectors | `0` (no text is not evidence) |
| `skill` | Share of required skills covered by the profile | `0.5` when no skills are required |
| `category` | Profile interest equals opportunity category | `0.5` when either is missing |
| `location` | Exact/containment match; online is location-free | `0.5` when either is missing |
| `time` | Opportunity start weekday is in availability | `0.5` when either is missing |
| `format` | Exact match; hybrid is compatible with onsite/online | `0.5` for `any` |

The neutral value prevents missing profile data from being punished as a
mismatch. The semantic component is different: comparing nothing to something
is not similarity, so it contributes zero.

### 6.4 Mandatory filters and personalisation

- Only `published` opportunities are eligible.
- Opportunities whose `end_time` is in the past are removed.
- If the profile has no signal at all (no bio, skills, interests, location,
  availability or format), the response is marked `personalized=false`, is
  ordered by soonest start time, and contains no personal explanations. The UI
  should show a "complete your profile" state instead of pretending the list
  is personalised.
- Explanations are generated only from observed matches. Neutral defaults never
  become reasons. Example reasons: matching category, matched skill names,
  matching location, online format, matching weekday.

### 6.5 Embedding strategy

The baseline is a deterministic signed-hashing embedder
(`hashing-blake2b-512-v1`), implemented without external model downloads. It is
fast, reproducible in CI, and adequate for showing the end-to-end contract.

`TextEmbedder` is the replacement seam. A multilingual or Vietnamese
sentence-transformer can be added later behind the same interface; embedding
vectors can then be persisted in `opportunity_embeddings` with `pgvector`.
Weights and the embedder name must be recorded so evaluation results can be
reproduced.

### 6.6 Explainability and fairness

- Scores are estimates, not guarantees of being selected by an organisation.
- The API returns component scores and human-readable reasons, not just a total.
- Sensitive attributes (gender, ethnicity, religion, health) are not accepted by
  the schema and must never be used for ranking.
- The service never infers protected traits from text.
- Low-confidence classification should be marked "Cần kiểm tra" rather than
  auto-approved (future classifier module).

## 7. API contract

Base URL is deployment-specific. The service exposes OpenAPI docs at `/docs`.

### `GET /health`

```json
{
  "status": "ok",
  "service": "volunteer-connect-ai",
  "service_version": "0.1.0",
  "model_version": "hybrid-hashing-v1",
  "embedding_model": "hashing-blake2b-512-v1"
}
```

### `POST /v1/recommendations`

Request (abridged):

```json
{
  "profile": {
    "user_id": "u-1",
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
  "limit": 10,
  "now": "2026-12-13T09:00:00Z"
}
```

`now` is optional and exists for reproducible evaluation; production callers
should omit it. `limit` is clamped by schema validation to `1..50`, and the
candidate list is capped at 500 per request.

Response:

```json
{
  "model_version": "hybrid-hashing-v1",
  "generated_at": "2026-12-13T09:00:00Z",
  "personalized": true,
  "results": [
    {
      "opportunity_id": "opp-1",
      "total_score": 88.92,
      "components": {
        "semantic": 0.6306,
        "skill": 1.0,
        "category": 1.0,
        "location": 1.0,
        "time": 1.0,
        "format": 1.0
      },
      "explanations": [
        "Nội dung hoạt động tương đồng với hồ sơ của bạn.",
        "Kỹ năng phù hợp: Ngoại ngữ.",
        "Cùng lĩnh vực quan tâm: Giáo dục.",
        "Địa điểm phù hợp: Hà Nội.",
        "Thời gian rảnh của bạn trùng với lịch hoạt động.",
        "Hình thức tham gia phù hợp."
      ]
    }
  ]
}
```

### Client integration contract

The Flutter flow will be:

1. Load `published`, non-expired opportunities from Supabase as usual.
2. Map `Activity` and the current `AppUser` profile to the request schema.
3. Call the AI service with a short timeout (target 2–3 seconds).
4. On success, render ranked results with score and reasons.
5. On timeout/error, fall back to the existing local `filterActivities` flow and
   show a non-blocking notice. Discovery must never depend on the AI service.

The AI service is read-only and receives only the fields needed for matching.
No auth token or service-role credential is sent to it.

The current `users` profile stores `name`, `bio`, `skills` and `university`. The
integration therefore needs a small schema/UI extension for `interests`,
`availability` and `participation_format`; until then the client can send the
available fields and the service will treat the missing ones neutrally.

## 8. Cross-cutting concerns

### Security

- HTTPS in production; CORS restricted through `AI_CORS_ORIGINS`.
- The AI service runs on a private network or behind an API gateway; it has no
  database credentials.
- Rate-limit the public API at the gateway (not implemented in the app process).
- Validate and cap all input (Pydantic + list limits).

### Privacy

- Profiles are opt-in and minimal. `bio` is optional; recommendations work with
  structured fields only.
- Do not log profile text at INFO level. Log request IDs, counts and latency.
- Document retention for generated recommendations if they are persisted.

### Resilience

- The AI service is stateless and horizontally scalable.
- Flutter falls back to local search/filtering if the service is down.
- Ranking is deterministic for a fixed input and clock, which makes incident
  reproduction possible.

### Performance

- Hashing embedding is O(tokens) and the service scores the candidate list in a
  single pass.
- Target p95 under 300 ms for 500 candidates in a single region; verify with a
  benchmark before publishing numbers.
- For larger corpora, precompute opportunity vectors and use `pgvector` or an
  in-memory index.

### Observability

- `/health` exposes service and model versions.
- Log `model_version`, candidate count, result count, latency and fallback
  reason. Never log raw profile text.

## 9. Testing strategy

| Layer | Tool | What is covered |
| --- | --- | --- |
| Flutter unit | `flutter test` | State transitions, filtering, models |
| Flutter widget | `flutter test` | Key screens and permission flows |
| AI unit | `python -m unittest` | Preprocessing, embeddings, component scores, ranking, filters |
| AI API | FastAPI `TestClient` | Request validation, response contract, expiry filtering |
| Manual/extended | Demo scripts + labelled data | Precision@K, Recall@K, NDCG@K (future) |

Commands:

```bash
# Flutter (from repository root)
flutter test
flutter analyze

# AI service
cd ai_service
python -m unittest discover -s tests -v
```

Current AI suite: 52 tests covering the scoring formula, neutral defaults,
expiry/status filtering, personalisation guard, explanations, and the HTTP
contract.

## 10. Deployment

| Component | Target | Notes |
| --- | --- | --- |
| Flutter web | Static hosting (e.g. Vercel) | Inject `SUPABASE_URL` and `SUPABASE_ANON_KEY` with `--dart-define` |
| Android | Google Play internal testing | Signing config required before release |
| Supabase | Hosted project | Apply schema/RLS migrations; no service key in the client |
| AI service | Container (Cloud Run/Fly/Render) | `ai_service/Dockerfile`, `/health` probe, private ingress recommended |

The AI service container runs:

```bash
docker build -t vco-ai-service ai_service
docker run --rm -p 8000:8000 -e AI_CORS_ORIGINS=https://app.example.com vco-ai-service
```

## 11. Architectural decisions and open questions

### Decisions

| ID | Decision | Rationale |
| --- | --- | --- |
| AD-1 | Supabase BaaS instead of a custom backend | Fits the MVP timeline; Auth, Postgres and RLS are sufficient |
| AD-2 | Separate stateless AI service | Testable, replaceable, no DB credentials, can scale independently |
| AD-3 | Content-based hybrid ranking first | No interaction history needed; explainable; suitable for cold start |
| AD-4 | Deterministic hashing embeddings for the baseline | No model download, fast CI, stable contract |
| AD-5 | Server-side ranking with client fallback | Keeps the client simple and discovery resilient |
| AD-6 | Single `AppState` with service injection | Consistent with the existing app; tests inject seeded data |

### Open questions

1. Which Vietnamese/multilingual embedding model will replace the baseline, and
   what is its licence and inference cost?
2. Will recommendations be persisted in `recommendations`, or generated on
   demand? Persistence enables analytics but adds retention duties.
3. Should the service receive raw profile text, or only precomputed user
   vectors? The latter reduces privacy exposure but complicates profile edits.
4. What labelled dataset will be used for Precision@K / NDCG@K evaluation?
5. Where will the AI service be hosted, and what gateway rate limits apply?
