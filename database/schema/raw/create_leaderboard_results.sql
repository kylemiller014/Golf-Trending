CREATE TABLE IF NOT EXISTS raw.leaderboard_results (

    raw_record_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    ingestion_run_id UUID NOT NULL
        REFERENCES raw.ingestion_runs(ingestion_run_id),

    source_package TEXT NOT NULL DEFAULT 'golfastr',

    source_function TEXT NOT NULL DEFAULT 'load_leaderboard',

    ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    tour_code TEXT NOT NULL,

    season SMALLINT NOT NULL,

    position INTEGER,

    source_player_id TEXT NOT NULL,

    player_name TEXT,

    total_score INTEGER,

    score_to_par TEXT,

    source_tournament_id TEXT NOT NULL,

    tournament_name TEXT NOT NULL

);