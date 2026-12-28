CREATE TABLE IF NOT EXISTS raw.tee_times (

    raw_record_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    ingestion_run_id UUID NOT NULL
        REFERENCES raw.ingestion_runs(ingestion_run_id),

    source_package TEXT NOT NULL DEFAULT 'golfastr',

    source_function TEXT NOT NULL DEFAULT 'load_tee_times',

    ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    tour_code TEXT NOT NULL,

    season SMALLINT NOT NULL,

    source_tournament_id TEXT NOT NULL,

    tournament_name TEXT,

    round_number SMALLINT NOT NULL,

    group_number SMALLINT,

    tee_time TIMESTAMP WITHOUT TIME ZONE,

    timezone TEXT,

    start_tee SMALLINT,

    source_course_id TEXT,

    course_name TEXT,

    source_player_id TEXT NOT NULL,

    player_name TEXT

);