CREATE TABLE IF NOT EXISTS raw.player_season_strokes_gained (

    raw_record_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    ingestion_run_id UUID NOT NULL
        REFERENCES raw.ingestion_runs(ingestion_run_id),

    source_package TEXT NOT NULL DEFAULT 'golfastr',

    source_function TEXT NOT NULL DEFAULT 'load_strokes_gained',

    ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    tour_code TEXT NOT NULL,

    season SMALLINT NOT NULL,

    source_player_id TEXT NOT NULL,

    player_name TEXT,

    country TEXT,

    sg_putt DOUBLE PRECISION,

    sg_arg DOUBLE PRECISION,

    sg_app DOUBLE PRECISION,

    sg_ott DOUBLE PRECISION,

    sg_t2g DOUBLE PRECISION,

    sg_total DOUBLE PRECISION,

    rounds INTEGER

);