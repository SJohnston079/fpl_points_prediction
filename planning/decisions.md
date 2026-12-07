2026-09-14: Monorepo for the whole project (ingestion, dbt, forecasting, orchestration).

2026-09-14: DuckDB file path kept as a simple fixed constant for now, not a setting —revisit if a second (e.g. cloud) environment is actually added.

2026-09-14: Orchestrator choice (Airflow vs. Dagster) left open until Phase 4.

2026-09-14: Adopting GitHub Issues as a lightweight, as-you-go capture habit — not planned in advance, not a full backlog system.

2026-09-14: Phase 1 scope is raw FPL bootstrap ingestion only, correctly batched with no overwrites. dbt staging models deferred to Phase 2.

2026-09-14: Config split: schemas/loader (code) separate from per-source meta.yml / schema.yml (data), one subfolder per source under config/sources/.

2026-09-14: Config loaded once at run entry point and passed explicitly to functions, rather than re-read from within each module.

2026-09-30: Ingestion runs in fail-fast mode — any failure during a batch immediately raises an error and aborts the batch, rather than continuing with partial data. Chosen to keep orchestrator retry semantics simple (a retry always re-attempts a clean, complete batch).

2026-09-30: Each ingested file is written to disk immediately as it's fetched. File-level metadata (url, status_code, timestamps, file size, checksum) is accumulated in memory during the batch and written once, atomically, as a single `manifest.json` in the same directory as that batch's data files — not appended incrementally to disk. This keeps the manifest's presence a reliable, all-or-nothing signal (see below).

2026-09-30: `manifest.json` is the standard filename for this file, matching common industry convention for combined batch/file-manifest metadata.

2026-09-30: The presence of `manifest.json` in a batch folder is the sole indicator that the batch completed successfully — no separate `_COMPLETE`/status field is needed inside the file itself. A crashed or partial batch simply never produces a `manifest.json`, regardless of what raw data files exist alongside it. Downstream readers (e.g. dbt) should never treat a batch folder as valid without checking for this file first.

2026-09-30: The manifest schema has no per-file success/failure field. Because ingestion is fail-fast (see above), a `manifest.json` that exists at all only ever contains fully-successful file entries by construction — there is no partial-success state to represent.

2026-09-30: Orchestration granularity — the general principle is: bundle into one task whatever must succeed or fail together atomically; split into separate tasks whatever can succeed or fail independently. Under this principle, each data source's ingestion (fetch all its files, then write its manifest) stays a single atomic task, while different sources become separate tasks from each other, so one source's failure doesn't block or force a retry of an already-successful source. Exact task boundaries and orchestrator choice (Airflow vs. Dagster) remain open, to be settled in Phase 4.

2026-09-30: Raw ingestion writes each batch to a temporary/staging location first, then atomically renames the entire batch folder into its permanent location in `data/raw/` as the final step — this is a single atomic directory rename, not a file-by-file move. A batch that crashes partway leaves an incomplete folder only in the temp location, never in permanent raw storage, so there's no cleanup process needed for failed batches in the real data — the temp location itself can be wiped indiscriminately on startup, since nothing there is meant to be trusted. Exact name for this temporary location is still open — "staging" is already used for the dbt layer, so a different term is needed to avoid confusion between the two.

2026-10-05: Writes the batch to data/temp/'<source>'/<batch_id>/. Thus all we need to do is rename "temp" to "raw".

2026-10-05: Raw files are written to disk unmodified (`response.content` as bytes, no `.json()` parsing or re-serialization), preserving byte-for-byte fidelity with what the source actually returned.

2026-10-05: File extension/type is decided by the calling source-specific fetcher (e.g. passing `'bootstrap_static.json'` as the filename), not inferred or chosen by the generic path/writer utilities, which stay content-agnostic.

2026-10-05: Checksum algorithm is SHA-256 — chosen over BLAKE2b specifically because SHA-256 is natively callable in DuckDB SQL with no extension required, which matters if DuckDB itself is ever used to independently verify a file against its manifest entry.

2026-10-12: The DuckDB database lives at data/warehouse/warehouse.duckdb (gitignored), in its own folder so each folder in data/ maps to one trust level: raw is irreplaceable, temp is scratch, warehouse is rebuildable. Rule: everything in the warehouse must be regenerable by re-running the pipeline over raw, so nothing should exist only there.

2026-10-12: dbt connects to DuckDB through profiles.yml (adapter type plus the path to the database file). Committing it is fine here because a DuckDB profile holds no credentials. The usual advice to keep profiles out of repos is about secrets. If a secret ever appears, read it via env_var() rather than writing it in the file. dbt reads the process environment and does not load .env files itself.

2026-11-02: Staging models follow dbt's "How we style our dbt models" guide for column naming, with the departures listed below. Columns use snake_case and business terminology over source terminology (gameweek not event, price not cost, country not region). Keys are named <object>\_id and cast to VARCHAR along with the codes. Booleans take an is_ or has_ prefix, dates end in _date, timestamps end in _at, and event dates are past tense. Anything that changes over time carries its scope as a trailing suffix after the metric, using _total for season to date, _gameweek for the current gameweek and _next_gameweek for the one after, so that columns for one metric sort together. Position-level ranks use a _by_position suffix. Unmarked columns are snapshots as of the fetch, or rates that are season-level by definition (_per_90, _per_game). Floats are cast to DOUBLE PRECISION. Struct and list columns (price_change_projections, scout_risks) and empty or useless columns (the *_text set-piece fields, photo) are left out of staging for now, since raw keeps everything. Deliberate departures from the guide are grouping columns by topic instead of data type, because of the column count, and keeping the ict_index abbreviation as a domain term. Still open are the price units, decoding of the status codes, the timezone of news_added_at, and the batch identifier needed for a unique key.

2026-11-30: Points is the word used for all fantasy points, whether scored by a player or by a fantasy team, and the entity is named in the column (for example `points_total` for a player and `highest_fantasy_team_points` for a fantasy team). Score is not used. This applies the existing rule of business terminology over source terminology.

2026-11-30: fantasy_team, is the terminology used to refer to a particular FPL team (NOT a real life premier league team)

2026-11-30: Leaning towards ingesting the fixtures table next, to understand how data needs to be processed for inference. Not yet confirmed.

2026-12-07: OPEN, how dbt gets the batch id and reads raw JSON. Deferred, with batch_4 hardcoded in the bootstrap_static source for now. The core question is whether a dbt run processes one batch passed in by the orchestrator, or rebuilds from all valid batches in raw with batch_id as a column. The second fits the rule that the warehouse must be regenerable from raw. Loading options are 1) keep the dbt-duckdb external source reading files in place, with a path or glob, 2) an orchestrator task loads raw into a DuckDB table with batch_id added, 3) a dbt macro finds batches with a manifest.json. If an id is passed it would go via --vars or env_var. Revisit when the staging unique key batch identifier is tackled, or at Phase 4.

2026-12-07: Staging models are named stg_fpl_api__<source_table>[__<nested_table>]. The first slot is the dbt source (fpl_api), the second is the source table (bootstrap_static, fixtures), and a third slot is added only when a file holds several tables or a nested struct is split into its own model (e.g. stg_fpl_api__bootstrap_static__elements). Double underscores separate slots and single underscores stay inside a slot. The source and source table slots follow dbt's stg_<source>__<entity> convention, while the nested slot is my own extension. Chosen to follow convention closely and because model names are unique project-wide, so a second source with a matching table name would otherwise force a rename. The last slot should say what one row is. Names are snake_case throughout.