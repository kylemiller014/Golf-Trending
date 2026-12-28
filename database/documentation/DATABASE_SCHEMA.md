# Golf Reporting Engine — Database Schema

**Status:** Proposed v1 design  
**Initial scope:** PGA Tour data, seasons 2021–2026  
**Database:** PostgreSQL  
**Primary ingestion package:** `golfastr`

## 1. Purpose

This document defines the proposed PostgreSQL data model for the Golf Reporting Engine. The database will preserve historical PGA Tour data, support repeatable weekly updates, and provide a consistent foundation for player-form analysis, course history, momentum metrics, weekly reporting, and a future web application.

The design is based on the datasets documented in the `golfastr Data Dictionary` dated 2026-12-08. It is a **logical first-pass design**, not a claim that every source identifier or relationship has already been verified. Before implementing constraints, the ETL exploration work must confirm identifier mappings, row grains, and any fields whose meaning is ambiguous.

## 2. Core design decisions

1. **Use one logical table per dataset across all seasons.** Do not create tables such as `raw.players_2021`, `raw.players_2022`, and so on. Store the season on each time-based record and filter by season.
2. **Keep raw source data separate from curated data.** Raw tables preserve source-shaped records and external IDs. Curated `core` tables resolve identities and relationships for reliable joins.
3. **Use internal surrogate keys for entities.** `player_key`, `tournament_key`, `course_key`, and `tournament_series_key` are database-generated keys. Source IDs remain in external-ID mapping tables and raw records.
4. **Treat all external IDs as text.** The data dictionary shows ESPN-style numeric-looking IDs and PGA-style IDs such as `R2026006`. Text also preserves leading zeros and avoids assumptions about ID formats.
5. **Keep descriptive facts separate from derived analytics.** Leaderboards, hole scores, and shots belong in the core data layer. Form scores, momentum, course-fit scores, and rankings belong in `analytics` and `reporting`.
6. **Make weekly outputs reproducible.** Store the reporting date / snapshot date and the target tournament on derived weekly outputs.
7. **Do not partition tables initially.** Add indexes first and measure performance. If shot-level or hole-level tables eventually warrant partitioning, use PostgreSQL declarative partitioning by season without changing the logical table names.

## 3. Database schemas

The project should use four application schemas, plus PostgreSQL's default `public` schema if needed for administration.

| Schema | Responsibility | Data lifecycle |
|---|---|---|
| `raw` | Source-shaped extracts from `golfastr`, including source IDs and ingestion metadata | Append or safely replace a source extract; preserve enough information to reproduce loads |
| `core` | Curated relational warehouse with canonical players, tournaments, courses, and fact records | Upserted from validated raw data |
| `analytics` | Reusable analytical outputs such as player form, strokes-gained aggregates, course history, and momentum | Recomputed when source data or metric definitions change |
| `reporting` | Stable datasets and views consumed by weekly articles, graphics, dashboards, and APIs | Rebuilt or snapshotted for each reporting cycle |

`core` is an intentional addition to the initial `raw` / `analytics` / `reporting` plan. It prevents source-specific IDs and inconsistent source naming from leaking into every analytical query.

## 4. Logical data flow

```text
golfastr
   |
   v
raw  - source-shaped datasets + ingestion metadata
   |
   v
core - canonical IDs, dimensions, and detailed fact tables
   |
   v
analytics - reusable metrics and historical aggregates
   |
   v
reporting - weekly tournament outputs for articles / web front end
```

## 5. Entity relationship diagram

The diagram shows the proposed curated (`core`) relationships. The raw schema intentionally retains source identifiers and does not need to mirror every foreign key in `core`.

```mermaid
erDiagram
    PLAYERS ||--o{ PLAYER_EXTERNAL_IDS : has
    PLAYERS ||--o{ TOURNAMENT_RESULTS : records
    PLAYERS ||--o{ ROUND_HOLES : plays
    PLAYERS ||--o{ SHOTS : hits
    PLAYERS ||--o{ TEE_TIMES : receives
    PLAYERS ||--o{ PLAYER_SEASON_SG : has

    TOURNAMENT_SERIES ||--o{ TOURNAMENTS : groups
    TOURNAMENTS ||--o{ TOURNAMENT_EXTERNAL_IDS : has
    TOURNAMENTS ||--o{ TOURNAMENT_RESULTS : contains
    TOURNAMENTS ||--o{ ROUND_HOLES : contains
    TOURNAMENTS ||--o{ SHOTS : contains
    TOURNAMENTS ||--o{ TEE_TIMES : schedules
    TOURNAMENTS ||--o{ TOURNAMENT_COURSES : uses
    TOURNAMENTS ||--o{ COURSE_SETUP : defines

    COURSES ||--o{ TOURNAMENT_COURSES : assigned_to
    COURSES ||--o{ SHOTS : played_on
    COURSES ||--o{ COURSE_SETUP : configured_by
    COURSES ||--o{ TEE_TIMES : used_for

    TOURNAMENT_COURSES }o--|| TOURNAMENTS : links
    TOURNAMENT_COURSES }o--|| COURSES : links
```

## 6. Raw schema — source-aligned tables

Raw tables should preserve the grain and field names returned by `golfastr` as closely as practical. Add standard ingestion metadata to every raw table:

- `ingestion_run_id UUID NOT NULL`
- `source_package TEXT NOT NULL DEFAULT 'golfastr'`
- `source_function TEXT NOT NULL`
- `ingested_at TIMESTAMPTZ NOT NULL DEFAULT now()`
- `tour_code TEXT NOT NULL` where the source supports a tour selection
- `season SMALLINT NOT NULL` for season-specific datasets

The raw layer is not the place to force all provider identifiers into one ID system. Keep source ID fields as `TEXT`.

### 6.1 `raw.ingestion_runs`

One row per ETL execution. This is the parent record referenced by raw tables.

| Column | Suggested PostgreSQL type | Notes |
|---|---|---|
| `ingestion_run_id` | `UUID` PK | Generated by the R pipeline |
| `started_at` | `TIMESTAMPTZ` | Run start |
| `finished_at` | `TIMESTAMPTZ` NULL | Run completion |
| `status` | `TEXT` | e.g. `running`, `succeeded`, `failed` |
| `golfastr_version` | `TEXT` NULL | Package version used |
| `season_start` | `SMALLINT` NULL | First requested season |
| `season_end` | `SMALLINT` NULL | Last requested season |
| `notes` | `TEXT` NULL | Run context |
| `error_message` | `TEXT` NULL | Failure detail, if applicable |

### 6.2 `raw.tournaments` (from `load_schedule()`)

**Grain:** one scheduled tournament occurrence per tour and season.

| Source field | Suggested PostgreSQL type | Notes |
|---|---|---|
| `event_id` | `TEXT` | Preserve as `source_event_id` in raw; do not assume it is the same ID used by ShotLink |
| `tournament_name` | `TEXT` | Source event name |
| `start_date` | `DATE` | |
| `end_date` | `DATE` | |
| `season` | `SMALLINT` | Requested season |
| `tour_code` | `TEXT` | e.g. `PGA` |
| ingestion metadata | as above | |

Recommended raw uniqueness after verification: `(tour_code, season, event_id, ingestion_run_id)`. Raw data may be reloaded in a later run, so do not use this as the curated tournament key.

### 6.3 `raw.players` (from `load_players()`)

**Grain:** one player returned for a particular tour and season.

| Source field | Suggested PostgreSQL type | Notes |
|---|---|---|
| `player_id` | `TEXT` | Preserve as `source_player_id`; verify provider namespace |
| `player_name` | `TEXT` | Source display name |
| `season` | `SMALLINT` | Requested season |
| `tour_code` | `TEXT` | |
| ingestion metadata | as above | |

Suggested raw uniqueness: `(tour_code, season, source_player_id, ingestion_run_id)`.

### 6.4 `raw.leaderboard_results` (from `load_leaderboard()`)

**Grain:** one player per tournament occurrence.

| Source field | Suggested PostgreSQL type | Notes |
|---|---|---|
| `position` | `INTEGER` NULL | Confirm treatment of CUT / WD / DQ records |
| `player_id` | `TEXT` | Source player ID; resolve through player ID mapping |
| `player_name` | `TEXT` NULL | Preserve source name |
| `total_score` | `INTEGER` NULL | |
| `score_to_par` | `TEXT` | Keep display representation until special values are understood |
| `tournament_id` | `TEXT` | Source tournament ID; namespace must be identified |
| `tournament_name` | `TEXT` | |
| `year` | `SMALLINT` | Store as `season` in the curated model |
| `tour_code` | `TEXT` | |
| ingestion metadata | as above | |

Candidate source grain key: `(tour_code, season, tournament_id, player_id)`. Validate this against all seasons before adding a unique constraint.

### 6.5 `raw.round_holes` (from `load_holes()`)

**Grain:** one player × tournament × round × hole.

Source fields documented: `player_id`, `player_name`, `position`, `tournament_id`, `tournament_name`, `round`, `hole`, `par`, `score`, `score_type`, `year`, `win_prob`, `win_prob_before`, `wpa`, `skill_rating`, `hole_order_source`, `field_avg`, `to_par`, `vs_field`, and `cume_to_par`.

| Field group | Suggested PostgreSQL type |
|---|---|
| IDs and names | `TEXT` |
| `year`, `round`, `hole`, `position`, `par`, `score`, `to_par`, `cume_to_par` | `SMALLINT` or `INTEGER` as appropriate |
| `win_prob`, `win_prob_before`, `wpa`, `skill_rating`, `field_avg`, `vs_field` | `DOUBLE PRECISION` |
| `score_type`, `hole_order_source` | `TEXT` |

Candidate source grain key: `(tour_code, season, tournament_id, player_id, round, hole)`. Verify whether course rotations or unusual event formats require `course_id` in the key.

### 6.6 `raw.player_season_strokes_gained` (from `load_strokes_gained()`)

**Grain:** one player × season in the returned dataset.

| Source field | Suggested PostgreSQL type | Notes |
|---|---|---|
| `player_id` | `TEXT` | Confirm identifier namespace |
| `player_name` | `TEXT` | |
| `country` | `TEXT` NULL | Country code in examples |
| `sg_putt`, `sg_arg`, `sg_app`, `sg_ott`, `sg_t2g`, `sg_total` | `DOUBLE PRECISION` | Preserve source precision |
| `rounds` | `INTEGER` | |
| `season` | `SMALLINT` | |
| `tour_code` | `TEXT` | Add from request context if not returned |
| ingestion metadata | as above | |

### 6.7 `raw.shots` (from `load_shots()`)

**Grain:** one shot. The dictionary does not show a source shot ID, so a deterministic natural key must be validated before enforcing uniqueness.

Documented fields include:

- Event/player context: `season`, `tournament_id`, `tournament_name`, `player_id`, `player_name`, `round`, `course_id`, `hole`
- Shot sequence and outcome: `hole_score`, `stroke`, `stroke_type`, `final_stroke`
- Distance and lie: `distance`, `distance_remaining`, `from_location`, `to_location`, `from_code`, `to_code`
- Description and coordinates: `play_by_play`, `from_x`, `from_y`, `to_x`, `to_y`
- Tracking measurements: `club_speed`, `ball_speed`, `smash_factor`, `spin_rate`, `spin_axis`, `launch_angle`, `launch_direction`, `apex_height`, `apex_range`, `apex_side`, `flight_time`

Use `TEXT` for IDs, labels, codes, and descriptions; `SMALLINT` / `INTEGER` for counts and sequence numbers; `BOOLEAN` for `final_stroke`; and `DOUBLE PRECISION` for measurements and coordinates. ShotLink fields have substantial missingness for some tracking measurements, so those columns must allow `NULL`.

Candidate natural key: `(tournament_id, player_id, round, hole, stroke)`, scoped by tour and season. Validate uniqueness across multi-course events and all seasons. If it is not reliably unique, retain a generated `shot_key` and allow duplicate source rows to be detected through a separate row hash.

### 6.8 `raw.tee_times` (from `load_tee_times()`)

**Grain:** one player × tournament × round tee-time record.

Documented fields: `season`, `tournament_id`, `tournament_name`, `round`, `group`, `tee_time`, `timezone`, `start_tee`, `course_id`, `course_name`, `player_id`, `player_name`.

Suggested types: IDs/names/timezone as `TEXT`; season/round/group/start_tee as `SMALLINT` or `INTEGER`; `tee_time` as `TIMESTAMPTZ` after confirming whether the returned timestamp is already localized or needs the `timezone` field applied.

Candidate grain key: `(tournament_id, player_id, round)`.

### 6.9 `raw.course_setup` (from `load_course_setup()`)

**Grain:** one tournament × round × course × hole setup record.

Documented fields: `season`, `tournament_id`, `tournament_name`, `round`, `course_id`, `hole`, `par`, `yardage`, `pin_x`, `pin_y`.

Suggested types: IDs/names as `TEXT`; season/round/hole/par/yardage as `SMALLINT` or `INTEGER`; pin coordinates as `DOUBLE PRECISION`.

Candidate grain key: `(tournament_id, round, course_id, hole)`.

### 6.10 `raw.player_id_map` (from `load_player_ids()`)

**Grain:** one matched player identity across provider ID systems.

Fields: `player_name`, `espn_player_id`, `pga_player_id`, `first_season`, `last_season`, `events_matched`.

Store provider IDs as `TEXT`; seasons/counts as `SMALLINT` / `INTEGER`. This mapping is important because player IDs in different `golfastr` datasets may come from different provider systems. Do not join facts on `player_id` alone until its namespace is confirmed.

### 6.11 `raw.event_id_map` (from `load_event_ids()`)

**Grain:** one matched event occurrence across ESPN and PGA Tour ID systems.

Fields: `espn_tournament_id`, `pga_tournament_id`, `year`, `tournament_name`, `pga_tournament_name`, `start_date`, `field_overlap`.

Store both IDs as `TEXT`; year as `SMALLINT`; start date as `DATE`; field overlap as `DOUBLE PRECISION`. This mapping is the bridge between leaderboard/schedule identifiers and ShotLink tournament identifiers where applicable.

## 7. Core schema — curated relational tables

The `core` schema resolves source-specific IDs into internal keys. These are the primary tables that analytics should query.

### 7.1 `core.players`

**Grain:** one canonical golfer.

| Column | Type | Key / notes |
|---|---|---|
| `player_key` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK |
| `canonical_name` | `TEXT NOT NULL` | Current preferred display name |
| `country_code` | `TEXT` NULL | Optional; source may vary |
| `created_at` | `TIMESTAMPTZ NOT NULL DEFAULT now()` | |
| `updated_at` | `TIMESTAMPTZ NOT NULL DEFAULT now()` | |

Do not use the player's name as a primary key.

### 7.2 `core.player_external_ids`

**Grain:** one external identifier for one canonical player.

| Column | Type | Key / notes |
|---|---|---|
| `player_external_id_key` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK |
| `player_key` | `BIGINT NOT NULL` | FK → `core.players` |
| `source_system` | `TEXT NOT NULL` | e.g. `espn`, `pga_tour` |
| `external_player_id` | `TEXT NOT NULL` | Preserve as text |
| `valid_from_season` | `SMALLINT` NULL | From ID map if available |
| `valid_to_season` | `SMALLINT` NULL | |

Unique constraint: `(source_system, external_player_id)`. The mapping process must flag ambiguous or one-to-many matches rather than silently assigning a player.

### 7.3 `core.tournament_series`

**Grain:** one recurring tournament identity across seasons (for example, the same annual tournament series).

| Column | Type | Key / notes |
|---|---|---|
| `tournament_series_key` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK |
| `tour_code` | `TEXT NOT NULL` | Initially `PGA` |
| `canonical_name` | `TEXT NOT NULL` | Stable series name |

This table enables course-history and tournament-history analysis across multiple annual event occurrences, even if the displayed event name changes slightly.

### 7.4 `core.tournaments`

**Grain:** one tournament occurrence in one season.

| Column | Type | Key / notes |
|---|---|---|
| `tournament_key` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK |
| `tournament_series_key` | `BIGINT` NULL | FK → `core.tournament_series` |
| `tour_code` | `TEXT NOT NULL` | |
| `season` | `SMALLINT NOT NULL` | 2021–2026 initial backfill; future seasons appended |
| `tournament_name` | `TEXT NOT NULL` | Name for this occurrence |
| `start_date` | `DATE` NULL | |
| `end_date` | `DATE` NULL | |
| `created_at` | `TIMESTAMPTZ NOT NULL DEFAULT now()` | |

Do not use a season-specific provider event ID as the permanent tournament primary key.

### 7.5 `core.tournament_external_ids`

**Grain:** one provider ID for one tournament occurrence.

| Column | Type | Key / notes |
|---|---|---|
| `tournament_external_id_key` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK |
| `tournament_key` | `BIGINT NOT NULL` | FK → `core.tournaments` |
| `source_system` | `TEXT NOT NULL` | e.g. `espn`, `pga_tour`, `shotlink` |
| `external_tournament_id` | `TEXT NOT NULL` | Preserve prefixes and leading zeros |

Unique constraint: `(source_system, external_tournament_id)` after confirming IDs are globally unique within that provider. If IDs are only unique per tour, include `tour_code` in this mapping key.

### 7.6 `core.courses`

**Grain:** one canonical physical course.

| Column | Type | Key / notes |
|---|---|---|
| `course_key` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK |
| `canonical_name` | `TEXT` NULL | |
| `city` | `TEXT` NULL | Future enrichment |
| `region` | `TEXT` NULL | Future enrichment |
| `country_code` | `TEXT` NULL | Future enrichment |

### 7.7 `core.tournament_courses`

**Grain:** one course assignment / source course identifier used for a tournament occurrence.

| Column | Type | Key / notes |
|---|---|---|
| `tournament_course_key` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK |
| `tournament_key` | `BIGINT NOT NULL` | FK → `core.tournaments` |
| `course_key` | `BIGINT` NULL | FK → `core.courses` |
| `source_course_id` | `TEXT` NULL | Provider course ID, scoped to event if necessary |
| `course_name_at_event` | `TEXT` NULL | Source display name |

This bridge supports tournaments played across multiple courses and avoids assuming a `course_id` is globally unique before it has been checked.

### 7.8 `core.tournament_results`

**Grain:** one player × tournament occurrence.

| Column | Type | Key / notes |
|---|---|---|
| `tournament_result_key` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK |
| `tournament_key` | `BIGINT NOT NULL` | FK → `core.tournaments` |
| `player_key` | `BIGINT NOT NULL` | FK → `core.players` |
| `position` | `INTEGER` NULL | Finishing position where available |
| `total_score` | `INTEGER` NULL | |
| `score_to_par_display` | `TEXT` NULL | Preserve source display value |
| `score_to_par_numeric` | `SMALLINT` NULL | Populate only when safely parseable |
| `source_player_name` | `TEXT` NULL | Retain source name for auditing |
| `source_tournament_name` | `TEXT` NULL | Retain source name for auditing |
| `created_at` | `TIMESTAMPTZ NOT NULL DEFAULT now()` | |

Unique constraint: `(tournament_key, player_key)`, subject to confirmation for team events or unusual formats.

### 7.9 `core.round_holes`

**Grain:** one player × tournament × round × hole.

| Column | Type | Key / notes |
|---|---|---|
| `round_hole_key` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK |
| `tournament_key` | `BIGINT NOT NULL` | FK → `core.tournaments` |
| `player_key` | `BIGINT NOT NULL` | FK → `core.players` |
| `tournament_course_key` | `BIGINT` NULL | FK → `core.tournament_courses` |
| `round_number` | `SMALLINT NOT NULL` | |
| `hole_number` | `SMALLINT NOT NULL` | |
| `position` | `INTEGER` NULL | Source position if meaningful at this grain |
| `par` | `SMALLINT` NULL | |
| `score` | `SMALLINT` NULL | |
| `score_type` | `TEXT` NULL | e.g. PAR, BOGEY, BIRDIE |
| `win_prob` | `DOUBLE PRECISION` NULL | |
| `win_prob_before` | `DOUBLE PRECISION` NULL | |
| `wpa` | `DOUBLE PRECISION` NULL | |
| `skill_rating` | `DOUBLE PRECISION` NULL | |
| `hole_order_source` | `TEXT` NULL | |
| `field_avg` | `DOUBLE PRECISION` NULL | |
| `to_par` | `SMALLINT` NULL | |
| `vs_field` | `DOUBLE PRECISION` NULL | |
| `cume_to_par` | `SMALLINT` NULL | |

Unique constraint: `(tournament_key, player_key, round_number, hole_number)`, to be validated against course rotations and source duplicates.

### 7.10 `core.shots`

**Grain:** one player shot in a tournament round and hole.

| Column | Type | Key / notes |
|---|---|---|
| `shot_key` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK |
| `tournament_key` | `BIGINT NOT NULL` | FK → `core.tournaments` |
| `player_key` | `BIGINT NOT NULL` | FK → `core.players` |
| `tournament_course_key` | `BIGINT` NULL | FK → `core.tournament_courses` |
| `round_number` | `SMALLINT NOT NULL` | |
| `hole_number` | `SMALLINT NOT NULL` | |
| `stroke_number` | `SMALLINT NOT NULL` | Source `stroke` sequence |
| `hole_score` | `SMALLINT` NULL | |
| `stroke_type` | `TEXT` NULL | |
| `final_stroke` | `BOOLEAN` NULL | |
| `distance` | `DOUBLE PRECISION` NULL | |
| `distance_remaining` | `DOUBLE PRECISION` NULL | |
| `from_location`, `to_location` | `TEXT` NULL | |
| `from_code`, `to_code` | `TEXT` NULL | |
| `play_by_play` | `TEXT` NULL | |
| `from_x`, `from_y`, `to_x`, `to_y` | `DOUBLE PRECISION` NULL | Coordinates |
| `club_speed`, `ball_speed`, `smash_factor` | `DOUBLE PRECISION` NULL | Often missing in source |
| `spin_rate`, `spin_axis`, `launch_angle`, `launch_direction` | `DOUBLE PRECISION` NULL | Often missing in source |
| `apex_height`, `apex_range`, `apex_side`, `flight_time` | `DOUBLE PRECISION` NULL | Often missing in source |

Candidate uniqueness: `(tournament_key, player_key, round_number, hole_number, stroke_number)`. Confirm before creating the constraint. A row hash can be retained in the raw layer to detect changed or duplicated source records.

### 7.11 `core.tee_times`

**Grain:** one player × tournament × round tee-time assignment.

| Column | Type | Key / notes |
|---|---|---|
| `tee_time_key` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK |
| `tournament_key` | `BIGINT NOT NULL` | FK → `core.tournaments` |
| `player_key` | `BIGINT NOT NULL` | FK → `core.players` |
| `tournament_course_key` | `BIGINT` NULL | FK → `core.tournament_courses` |
| `round_number` | `SMALLINT NOT NULL` | |
| `group_number` | `SMALLINT` NULL | Source `group` |
| `tee_time` | `TIMESTAMPTZ` NULL | Confirm source timezone handling |
| `timezone_name` | `TEXT` NULL | Source `timezone` |
| `starting_tee` | `SMALLINT` NULL | Source `start_tee` |

Candidate unique key: `(tournament_key, player_key, round_number)`.

### 7.12 `core.course_setup`

**Grain:** one tournament × round × course × hole setup record.

| Column | Type | Key / notes |
|---|---|---|
| `course_setup_key` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK |
| `tournament_key` | `BIGINT NOT NULL` | FK → `core.tournaments` |
| `tournament_course_key` | `BIGINT` NULL | FK → `core.tournament_courses` |
| `round_number` | `SMALLINT NOT NULL` | |
| `hole_number` | `SMALLINT NOT NULL` | |
| `par` | `SMALLINT` NULL | |
| `yardage` | `SMALLINT` NULL | |
| `pin_x`, `pin_y` | `DOUBLE PRECISION` NULL | |

Candidate unique key: `(tournament_key, tournament_course_key, round_number, hole_number)`.

### 7.13 `core.player_season_strokes_gained`

**Grain:** one player × tour × season.

| Column | Type | Key / notes |
|---|---|---|
| `player_season_sg_key` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK |
| `player_key` | `BIGINT NOT NULL` | FK → `core.players` |
| `tour_code` | `TEXT NOT NULL` | |
| `season` | `SMALLINT NOT NULL` | |
| `country_code` | `TEXT` NULL | Source `country` |
| `sg_putt`, `sg_arg`, `sg_app`, `sg_ott`, `sg_t2g`, `sg_total` | `DOUBLE PRECISION` NULL | |
| `rounds` | `INTEGER` NULL | |

Unique constraint: `(player_key, tour_code, season)`.

## 8. Analytics schema — planned derived tables

Do not create these until the core historical data is loaded and validated. Their formulas and exact columns should be documented separately in metric definitions.

| Table | Intended grain | Purpose |
|---|---|---|
| `analytics.player_round_strokes_gained` | player × tournament × round | Round-level SG aggregates from `summarise_strokes_gained(by = 'round')` or validated shot calculations |
| `analytics.player_tournament_strokes_gained` | player × tournament | Tournament-level SG averages and totals |
| `analytics.player_season_summary` | player × tour × season | Wins, top-5 / top-10 / top-25 counts, cuts, average finish, scoring metrics |
| `analytics.player_course_history` | player × course (or tournament series) | Prior starts, average finish, made-cut rate, top finishes, SG history |
| `analytics.player_form` | player × as-of date / target event | Recent-start form metrics over configured lookback windows |
| `analytics.player_momentum` | player × as-of date / target event × metric | Recent trend direction and slope |
| `analytics.tournament_field_strength` | tournament occurrence | Field size and strength indicators |
| `analytics.course_fit` | player × target tournament | Match between player skill profile and course profile |

Every time-sensitive analytics table should identify the calculation context, such as `as_of_date`, `season`, `target_tournament_key`, `lookback_events`, and/or `metric_version`. This prevents a new weekly run from silently overwriting what an earlier report showed.

## 9. Reporting schema — planned outputs

| View / table | Intended use |
|---|---|
| `reporting.weekly_field_rankings` | Ranked list for the upcoming tournament |
| `reporting.weekly_player_form` | Hot / cold and momentum tables |
| `reporting.weekly_course_history` | Players' historical performance at the venue / event |
| `reporting.weekly_tournament_preview` | Compact event-level facts and field summary |
| `reporting.player_profile` | Reusable player profile output for a future web front end |

Prefer views for outputs that are inexpensive and always current. Use snapshot tables for published weekly reports that must remain reproducible.

## 10. Indexing strategy

Create indexes after the first representative backfill and inspect query plans with `EXPLAIN (ANALYZE, BUFFERS)`. Initial candidates:

- `core.tournaments (season, tour_code)`
- `core.tournaments (tournament_series_key, season)`
- `core.player_external_ids (source_system, external_player_id)` — unique
- `core.tournament_external_ids (source_system, external_tournament_id)` — unique, subject to ID scope validation
- `core.tournament_results (player_key, tournament_key)` — unique
- `core.tournament_results (tournament_key, position)`
- `core.round_holes (tournament_key, player_key, round_number)`
- `core.shots (tournament_key, player_key, round_number, hole_number)`
- `core.player_season_strokes_gained (season, player_key)`

Do not add indexes to every column. Indexes improve common filters and joins but add storage and insert/update cost.

## 11. Historical loading and weekly update strategy

### Initial historical backfill

1. Load source datasets for seasons **2021 through 2026** into the raw tables.
2. Record each season / dataset load in `raw.ingestion_runs`.
3. Validate row counts, expected columns, identifier coverage, duplicate candidates, and missingness.
4. Resolve player and tournament IDs using the ID mapping datasets.
5. Upsert canonical records and facts into `core`.
6. Compare loaded counts by season and tournament before marking a season complete.

### Weekly refresh

1. Create an ingestion run.
2. Refresh the current schedule and tournament field / leaderboard data.
3. Reload or update in-progress tournament data as needed; live leaderboards and tee times can change during an event.
4. After the event is final, reconcile final leaderboard, hole, shot, and strokes-gained data.
5. Upsert into `core` using verified natural keys; do not blindly append duplicates.
6. Recompute affected analytics and create a dated reporting snapshot.

Historical source data may be corrected by providers. Therefore, the process should be **idempotent and correction-aware**, not strictly insert-only. Preserve raw extracts or run-level history so changes can be audited.

## 12. Data-quality checks required before enforcing constraints

- Confirm whether `load_schedule()` `event_id` and `load_leaderboard()` `tournament_id` are ESPN IDs and verify the mapping to PGA IDs used in ShotLink.
- Confirm the identifier namespace for `player_id` in each loader. The package documents ESPN ↔ PGA player ID mappings, so the same column name must not be assumed to mean the same provider ID everywhere.
- Test uniqueness of every proposed natural key across all six seasons, not just one sample tournament.
- Check for duplicate player/tournament/round/hole records and duplicate shots.
- Review how CUT, WD, DQ, ties, cancelled events, team events, and incomplete rounds are represented.
- Confirm whether `tee_time` values are timezone-aware and how the separate `timezone` field should be applied.
- Confirm whether `course_id` is globally stable or only meaningful within a tournament / season.
- Preserve nullable ShotLink measurements; the data dictionary shows high missingness in several ball-tracking fields.
- Compare the `load_strokes_gained()` season-level dataset with `summarise_strokes_gained()` outputs before deciding which source is authoritative for each grain.

## 13. Implementation order

Build and validate the schema incrementally rather than creating every table at once.

1. Create schemas: `raw`, `core`, `analytics`, `reporting`.
2. Create `raw.ingestion_runs` and the raw schedule, player, ID-map, and leaderboard tables.
3. Backfill one representative season and validate the identifier mappings.
4. Create `core.players`, `core.player_external_ids`, `core.tournament_series`, `core.tournaments`, and `core.tournament_external_ids`.
5. Load and verify all leaderboard results for 2021–2026.
6. Add hole scoring, tee times, and course setup.
7. Add ShotLink shots and strokes-gained data after their keys and historical coverage are confirmed.
8. Build analytics tables only after the core layer is dependable.

## 14. Source coverage and limitations

The `golfastr Data Dictionary` documents the following relevant source functions and datasets:

- `load_schedule()`
- `load_leaderboard()`
- `load_holes()`
- `load_players()`
- `load_strokes_gained()`
- `load_shots()`
- `load_tee_times()`
- `load_course_setup()`
- `load_player_ids()`
- `load_event_ids()`
- `calculate_strokes_gained()` and `summarise_strokes_gained()`

The package's analysis helpers (for example player summaries, player comparisons, tournament history, field strength, win leaders, top-10 leaders, made-cut leaders, scoring-average leaders, major championships, and tournament winners) are treated as **derived outputs**, not independent raw facts. They should be calculated from the persisted underlying data so the project can change formulas and reproduce results.

The dictionary provides example schemas and sample counts, primarily for 2026. It does not by itself prove historical availability, complete ShotLink coverage for every event, stable ID behavior across all seasons, or every natural key. Those items must be verified during the 2021–2026 backfill before finalizing production constraints.

---

## Change log

| Date | Change |
|---|---|
| 2026-12-28 | Initial proposed schema based on the `golfastr` data dictionary; added curated `core` schema and multi-provider ID mapping design. |
