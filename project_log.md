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

