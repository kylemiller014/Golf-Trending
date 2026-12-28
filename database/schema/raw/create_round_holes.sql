CREATE TABLE IF NOT EXISTS raw.round_holes (

    raw_record_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    ingestion_run_id UUID NOT NULL
        REFERENCES raw.ingestion_runs(ingestion_run_id),

    source_package TEXT NOT NULL DEFAULT 'golfastr',

    source_function TEXT NOT NULL DEFAULT 'load_holes',

    ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    tour_code TEXT NOT NULL,

    season SMALLINT NOT NULL,

    source_player_id TEXT NOT NULL,

    player_name TEXT,

    position INTEGER,

    source_tournament_id TEXT NOT NULL,

    tournament_name TEXT,

    round_number SMALLINT NOT NULL,

    hole_number SMALLINT NOT NULL,

    par SMALLINT,

    score SMALLINT,

    score_type TEXT,

    win_prob DOUBLE PRECISION,

    win_prob_before DOUBLE PRECISION,

    wpa DOUBLE PRECISION,

    skill_rating DOUBLE PRECISION,

    hole_order_source TEXT,

    field_avg DOUBLE PRECISION,

    to_par SMALLINT,

    vs_field DOUBLE PRECISION,

    cume_to_par SMALLINT

);