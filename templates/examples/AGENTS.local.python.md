# AGENTS.local.md — repo-specific rules

<!-- EXAMPLE: filled-in Python project. Copy, then replace with reality.
     Companion to the vendored AGENTS.md; this file wins on conflict. Cap: 150 lines. -->

**Doc set:** all 7

## What this is

Internal service that ingests supplier invoices, validates them against purchase orders, and
exposes an approval API. Used by the finance team through the web frontend.

## Stack

- Python 3.12, managed with `uv`
- FastAPI + Pydantic v2, SQLAlchemy 2.0 (async)
- PostgreSQL 16, Redis for the task queue
- Deployed as a container to Fly.io

## Commands

| Task | Command |
|---|---|
| Install | `uv sync --all-extras` |
| Run locally | `uv run fastapi dev src/app/main.py` |
| Unit tests | `uv run pytest tests/unit -q` |
| Integration tests | `uv run pytest tests/integration -q` (needs `docker compose up -d db redis`) |
| BDD / Gherkin | `uv run pytest tests/features -q` (pytest-bdd) |
| Lint + format | `uv run ruff check --fix . && uv run ruff format .` |
| Type check | `uv run mypy src` |
| Coverage (threshold: 85%) | `uv run pytest --cov=src --cov-fail-under=85` |
| Mutation (domain only) | `uv run mutmut run --paths-to-mutate src/app/domain` |
| Security scan | `uv run bandit -r src && uv run pip-audit` |
| All gates | `make check` |

## References

- [FastAPI](https://fastapi.tiangolo.com) — routing, dependencies, request validation.
- [SQLAlchemy 2.0](https://docs.sqlalchemy.org/en/20/) — async sessions, the 2.0 query style.
- [Pydantic v2](https://docs.pydantic.dev/latest/) — validators and model config; v1 answers
  found online are wrong here.
- `docs/specs/po-matching.md` — finance's matching rules. The code follows it, never the reverse.

## Layout

```
src/app/
  api/        FastAPI routers — HTTP only, no business logic
  domain/     pure business rules, no I/O, no framework imports
  adapters/   DB, Redis, external HTTP clients
  workers/    background jobs
tests/  unit/  integration/  features/
```

## Conventions specific to this repo

- `domain/` imports nothing from `api/` or `adapters/`. Enforced by `import-linter`.
- All DB access is async; no sync SQLAlchemy sessions anywhere.
- Money is `Decimal`, never `float`. Cents as integers at the DB boundary.
- Errors: raise domain exceptions from `domain/errors.py`; the API layer maps them to HTTP.
- Pydantic models for I/O boundaries only — internal functions take domain dataclasses.
- Migrations are Alembic; never edit a migration that has been merged.

## Boundaries — ask before touching

- `src/app/domain/matching.py` — the PO-matching rules; finance signs off on any change.
- Anything under `alembic/versions/` already merged to main.
- The invoice ingestion webhook contract — external suppliers post to it.

## Deviations from the standard doc set

<!-- None yet. Record any skipped file here, with the reason. -->
