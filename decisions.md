2026-09-14: Monorepo for the whole project (ingestion, dbt, forecasting, orchestration).
2026-09-14: DuckDB file path kept as a simple fixed constant for now, not a setting —revisit if a second (e.g. cloud) environment is actually added.
2026-09-14: GitHub auth/token deferred — not needed until a GitHub-hosted source is added; Phase 1's FPL live API source needs none.
2026-09-14: Orchestrator choice (Airflow vs. Dagster) left open until Phase 4.
2026-09-14: Adopting GitHub Issues as a lightweight, as-you-go capture habit — not planned in advance, not a full backlog system.
2026-09-14: Phase 1 scope is raw FPL bootstrap ingestion only, correctly batched with no overwrites. dbt staging models deferred to Phase 2.
2026-09-14: Config split: schemas/loader (code) separate from per-source meta.yml / schema.yml (data), one subfolder per source under config/sources/.
2026-09-14: Config loaded once at run entry point and passed explicitly to functions, rather than re-read from within each module.