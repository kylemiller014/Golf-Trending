# Golf Reporting Engine — PostgreSQL Table Script Plan

**Purpose:** Define the individual SQL files that will create the PostgreSQL tables in the `raw`, `core`, and `analytics` schemas.

**Initial historical scope:** PGA Tour seasons 2021–2026.

**Design reference:** `DATABASE_SCHEMA.md` (proposed v1 schema).

---

## 1. Recommended folder structure

```text
database/
└── schema/
    ├── 000_create_schemas.sql
    │
    ├── raw/
    │   ├── 001_create_ingestion_runs.sql
    │   ├── 002_create_tournaments.sql
    │   ├── 003_create_players.sql
    │   ├── 004_create_leaderboard_results.sql
    │   ├── 005_create_round_holes.sql
    │   ├── 006_create_player_season_strokes_gained.sql
    │   ├── 007_create_shots.sql
    │   ├── 008_create_tee_times.sql
    │   ├── 009_create_course_setup.sql
    │   ├── 010_create_player_id_map.sql
    │   └── 011_create_event_id_map.sql
    │
    ├── core/
    │   ├── 001_create_players.sql
    │   ├── 002_create_player_external_ids.sql
    │   ├── 003_create_tournament_series.sql
    │   ├── 004_create_tournaments.sql
    │   ├── 005_create_tournament_external_ids.sql
    │   ├── 006_create_courses.sql
    │   ├── 007_create_tournament_courses.sql
    │   ├── 008_create_tournament_results.sql
    │   ├── 009_create_round_holes.sql
    │   ├── 010_create_shots.sql
    │   ├── 011_create_tee_times.sql
    │   ├── 012_create_course_setup.sql
    │   └── 013_create_player_season_strokes_gained.sql
    │
    └── analytics/
        ├── 001_create_player_round_strokes_gained.sql
        ├── 002_create_player_tournament_strokes_gained.sql
        ├── 003_create_player_season_summary.sql
        ├── 004_create_player_course_history.sql
        ├── 005_create_player_form.sql
        ├── 006_create_player_momentum.sql
        ├── 007_create_tournament_field_strength.sql
        └── 008_create_course_fit.sql
```

Each table gets its own SQL file. The numeric prefixes make the intended execution order visible and help avoid foreign-key dependency errors.

---

## 2. Schema creation script

| Script | Purpose |
|---|---|
| `000_create_schemas.sql` | Create `raw`, `core`, `analytics`, and `reporting` schemas if they do not already exist. No tables are created in this file. |

Although this project phase is focused on `raw`, `core`, and `analytics` tables, create the `reporting` schema now so the database architecture is consistent with `DATABASE_SCHEMA.md`.

---

## 3. Raw table scripts

Raw tables preserve source-shaped records from `golfastr`, including provider IDs and ingestion metadata. They are not intended to be the main tables queried by the analytics engine.

| Script | Table | Source / grain |
|---|---|---|
| `raw/001_create_ingestion_runs.sql` | `raw.ingestion_runs` | One row per ETL execution. Parent record for raw data loads. |
| `raw/002_create_tournaments.sql` | `raw.tournaments` | `load_schedule()`; one scheduled tournament occurrence per tour and season. |
| `raw/003_create_players.sql` | `raw.players` | `load_players()`; one player returned for a tour and season. |
| `raw/004_create_leaderboard_results.sql` | `raw.leaderboard_results` | `load_leaderboard()`; one player per tournament occurrence. |
| `raw/005_create_round_holes.sql` | `raw.round_holes` | `load_holes()`; one player × tournament × round × hole. |
| `raw/006_create_player_season_strokes_gained.sql` | `raw.player_season_strokes_gained` | `load_strokes_gained()`; one player × tour × season. |
| `raw/007_create_shots.sql` | `raw.shots` | `load_shots()`; one shot. Candidate natural key must be validated. |
| `raw/008_create_tee_times.sql` | `raw.tee_times` | `load_tee_times()`; one player × tournament × round tee-time assignment. |
| `raw/009_create_course_setup.sql` | `raw.course_setup` | `load_course_setup()`; one tournament × round × course × hole setup record. |
| `raw/010_create_player_id_map.sql` | `raw.player_id_map` | `load_player_ids()`; mapping between provider player identifiers. |
| `raw/011_create_event_id_map.sql` | `raw.event_id_map` | `load_event_ids()`; mapping between provider tournament identifiers. |

### Raw-table implementation conventions

- Add `ingestion_run_id UUID NOT NULL` to each extracted raw table and reference `raw.ingestion_runs(ingestion_run_id)`.
- Add `source_package`, `source_function`, and `ingested_at` metadata to each raw table. Add `tour_code` and `season` when applicable.
- Keep external/provider IDs as `TEXT`; do not convert numeric-looking IDs to integers.
- Give each raw table a database-generated surrogate primary key (for example, `raw_record_key BIGINT GENERATED ALWAYS AS IDENTITY`).
- Do not initially enforce unverified natural-key uniqueness. Raw data may be captured across multiple ingestion runs; duplicates should be detectable and auditable rather than silently discarded.
- Preserve nullable ShotLink measurements. Do not make sparse tracking fields `NOT NULL`.

---

## 4. Core table scripts

Core tables are the curated relational model. They resolve source-specific identifiers to canonical player, tournament, and course keys. Analytics should use this layer rather than joining raw provider IDs directly.

| Script | Table | Grain / dependencies |
|---|---|---|
| `core/001_create_players.sql` | `core.players` | One canonical golfer. No table dependency. |
| `core/002_create_player_external_ids.sql` | `core.player_external_ids` | One external provider ID per canonical player; FK to `core.players`. |
| `core/003_create_tournament_series.sql` | `core.tournament_series` | One recurring tournament identity across seasons. No table dependency. |
| `core/004_create_tournaments.sql` | `core.tournaments` | One tournament occurrence per season; optional FK to `core.tournament_series`. |
| `core/005_create_tournament_external_ids.sql` | `core.tournament_external_ids` | One provider ID per tournament occurrence; FK to `core.tournaments`. |
| `core/006_create_courses.sql` | `core.courses` | One canonical physical course. No table dependency. |
| `core/007_create_tournament_courses.sql` | `core.tournament_courses` | Course assignment for a tournament occurrence; FKs to `core.tournaments` and `core.courses`. |
| `core/008_create_tournament_results.sql` | `core.tournament_results` | One player × tournament occurrence; FKs to `core.players` and `core.tournaments`. |
| `core/009_create_round_holes.sql` | `core.round_holes` | One player × tournament × round × hole; FKs to player, tournament, and optional tournament-course assignment. |
| `core/010_create_shots.sql` | `core.shots` | One player shot in a tournament round and hole; FKs to player, tournament, and optional tournament-course assignment. |
| `core/011_create_tee_times.sql` | `core.tee_times` | One player × tournament × round tee-time assignment; FKs to player, tournament, and optional tournament-course assignment. |
| `core/012_create_course_setup.sql` | `core.course_setup` | One tournament × round × course × hole setup record; FKs to tournament and optional tournament-course assignment. |
| `core/013_create_player_season_strokes_gained.sql` | `core.player_season_strokes_gained` | One player × tour × season; FK to `core.players`. |

### Core-table implementation conventions

- Use database-generated identity primary keys for canonical entities and fact records, as specified in `DATABASE_SCHEMA.md`.
- Use foreign keys for relationships between canonical core tables.
- Keep source/provider identifiers in the external-ID mapping tables; do not assume an ID from one `golfastr` function belongs to the same provider namespace as an identically named ID from another function.
- Add `created_at` / `updated_at` timestamps where appropriate.
- Apply candidate unique constraints only after the proposed grain has been tested across all available seasons and unusual event formats.

---

## 5. Analytics table scripts

These are planned derived tables. The script names can be reserved now, but **the final DDL should be written only after the source data has been loaded into `core` and the metric definitions are agreed**. The current schema design identifies their grain and purpose, but does not yet specify a complete set of columns or formulas. Creating arbitrary placeholder columns now would make the analytics model harder to maintain.

| Script | Table | Intended grain / purpose |
|---|---|---|
| `analytics/001_create_player_round_strokes_gained.sql` | `analytics.player_round_strokes_gained` | Player × tournament × round; round-level SG aggregates. |
| `analytics/002_create_player_tournament_strokes_gained.sql` | `analytics.player_tournament_strokes_gained` | Player × tournament; tournament-level SG averages and totals. |
| `analytics/003_create_player_season_summary.sql` | `analytics.player_season_summary` | Player × tour × season; wins, top finishes, cuts, average finish, and scoring metrics. |
| `analytics/004_create_player_course_history.sql` | `analytics.player_course_history` | Player × course or tournament series; prior starts, finish history, made-cut rate, and SG history. |
| `analytics/005_create_player_form.sql` | `analytics.player_form` | Player × as-of date / target event; recent-form metrics over defined lookback windows. |
| `analytics/006_create_player_momentum.sql` | `analytics.player_momentum` | Player × as-of date / target event × metric; recent trend and slope. |
| `analytics/007_create_tournament_field_strength.sql` | `analytics.tournament_field_strength` | One tournament occurrence; field-size and strength indicators. |
| `analytics/008_create_course_fit.sql` | `analytics.course_fit` | Player × target tournament; player-skill fit against course profile. |

### Analytics-table implementation conventions

- Store derived outputs separately from raw and core source facts.
- Record calculation context where applicable: `as_of_date`, `target_tournament_key`, `lookback_events`, and `metric_version`.
- Define the grain and calculation formula before writing each table's DDL.
- Make analytics tables rebuildable from validated core data and documented metric definitions.

---

## 6. Recommended execution order

### Step A — Create schemas

1. `000_create_schemas.sql`

### Step B — Create all raw tables

2. `raw/001_create_ingestion_runs.sql`
3. `raw/002_create_tournaments.sql`
4. `raw/003_create_players.sql`
5. `raw/004_create_leaderboard_results.sql`
6. `raw/005_create_round_holes.sql`
7. `raw/006_create_player_season_strokes_gained.sql`
8. `raw/007_create_shots.sql`
9. `raw/008_create_tee_times.sql`
10. `raw/009_create_course_setup.sql`
11. `raw/010_create_player_id_map.sql`
12. `raw/011_create_event_id_map.sql`

### Step C — Create core dimensions and mappings

13. `core/001_create_players.sql`
14. `core/002_create_player_external_ids.sql`
15. `core/003_create_tournament_series.sql`
16. `core/004_create_tournaments.sql`
17. `core/005_create_tournament_external_ids.sql`
18. `core/006_create_courses.sql`
19. `core/007_create_tournament_courses.sql`

### Step D — Create core fact tables

20. `core/008_create_tournament_results.sql`
21. `core/009_create_round_holes.sql`
22. `core/010_create_shots.sql`
23. `core/011_create_tee_times.sql`
24. `core/012_create_course_setup.sql`
25. `core/013_create_player_season_strokes_gained.sql`

### Step E — Create analytics tables after metric design

26–33. Create the eight analytics scripts in the order listed in Section 5, once their exact columns, keys, and formulas are defined.

---

## 7. Important note: baseline scripts versus migrations

The files under `database/schema/` define the initial, empty database structure. They are the baseline schema scripts.

After these scripts have been applied to a database that contains data, do not rely on editing an old `CREATE TABLE` file and rerunning it to change an existing table. `CREATE TABLE IF NOT EXISTS` will not modify an existing table. Track subsequent changes—adding columns, changing constraints, indexes, or data types—as new, ordered migration scripts under `database/migrations/` (for example, `001_add_metric_version_to_player_form.sql`).

This keeps a reproducible record of how the database evolved while still allowing each table's original definition to remain in its own file.

---

## 8. Out of scope for this script set

- `reporting` views and snapshot tables, which should be designed after the analytics outputs stabilize.
- Index creation beyond primary-key, foreign-key, and verified uniqueness constraints; query-specific indexes can be added after representative data has been loaded and query plans reviewed.
- R ETL functions, data upserts, duplicate detection, and validation checks. Those belong in the next implementation phase after the empty tables are created.

