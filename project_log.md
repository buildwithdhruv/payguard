# PayGuard Project Log

## Slice 1: Containerized FastAPI Health Skeleton
- **Status:** Completed
- **Built:** Initialized uv project and Git repo, added FastAPI/Uvicorn/SQLAlchemy/psycopg2-binary, implemented `src/payguard/main.py` with `GET /health`, created `Dockerfile` and `docker-compose.yml` (`app` + `postgres` + `pgdata` volume).
- **Decisions:** Kept `uv init`'s `src/payguard/` layout and `PYTHONPATH=/app/src` instead of moving to `app/main.py`; kept `/health` free of DB checks for liveness isolation; planned per-slice pushes to a GitHub remote for contribution tracking.
- **Failures / Edge Cases:** Avoided binding Uvicorn to `127.0.0.1` inside container; noted `depends_on` starts container without guaranteeing DB readiness; kept `pyproject.toml` copy ahead of `src/` copy to preserve build cache.
- **Next:** Begin Slice 2 (SQLAlchemy 2.0 models, DB session setup, and Alembic migrations).

### Slice 1 Cleanup
- **Fixed:**
  - Aligned `Dockerfile` base image with `.python-version` / `pyproject.toml` (`python:3.13-slim`).
  - Replaced unpinned `pip install` in `Dockerfile` with `uv sync --frozen --no-dev` (pinned `uv:0.13.12`) using layered caching and `.venv` on `PATH`.
  - Added `pg_isready` healthcheck and `condition: service_healthy` in `docker-compose.yml`.
  - Ignored `.env` and `.env.*` (allowing `!.env.example`) in `.gitignore`.
  - Cleaned up `pyproject.toml` description/unused script, `src/payguard/__init__.py`, and `src/payguard/main.py` formatting; noted Slice 1 (`ec3f878`) is already pushed to `origin/main`.

## Slice 2: Data Integrity
- **Status:** Completed
- **Built:** Added `sqlalchemy[asyncio]`, `alembic`, `asyncpg`, and `pydantic-settings`; created `src/payguard/config.py`, `src/payguard/db.py` (async engine, `Base` with naming conventions, `db_session` asynccontextmanager, `get_db` dependency), `src/payguard/models/` (`PaymentIntent`, `WebhookEvent`, `StrEnum` statuses), and `.env.example`. Initialized async Alembic (`alembic.ini`, `alembic/env.py`), generated and applied `644f7b541734_init.py`, updated `docker-compose.yml` to `postgresql+asyncpg://...`, and added `GET /health/db` in `src/payguard/main.py`.
- **Decisions:** Kept Slice 1's `src/payguard/models/` layout instead of `app/models/`; used `asyncpg` end-to-end across FastAPI and Alembic; used `UUID` PKs (`gen_random_uuid()`), `BigInteger` minor-unit amounts with `CHECK` constraints, `JSONB` payloads/metadata, timezone-aware timestamps, lowercase `StrEnum` values, and `ON DELETE SET NULL` FK from `webhook_events` to `payment_intents`; kept `GET /health` DB-free for liveness and added `GET /health/db` for readiness.
- **Failures / Edge Cases:** Alembic autogenerate does not emit `DROP TYPE` for PostgreSQL enums in `downgrade()`, so explicit `sa.Enum(...).drop(op.get_bind(), checkfirst=True)` calls were added and verified via `upgrade head` → `downgrade base` → `upgrade head`; escaped `%` in `alembic/env.py` when overriding `sqlalchemy.url` from `DATABASE_URL`; noted `docker compose up --build -d app` succeeded and both `/health` and `/health/db` returned `200 OK`.
- **Next:** Commit/push Slice 2, then begin Slice 3 (`POST /intents`, idempotency logic, Stripe Sandbox integration).

