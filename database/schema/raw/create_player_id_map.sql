CREATE TABLE IF NOT EXISTS raw.player_id_map (

    raw_record_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    ingestion_run_id UUID NOT NULL
        REFERENCES raw.ingestion_runs(ingestion_run_id),

    source_package TEXT NOT NULL DEFAULT 'golfastr',

    source_function TEXT NOT NULL DEFAULT 'load_player_ids',

    ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    tour_code TEXT NOT NULL DEFAULT 'PGA',

    player_name TEXT,

    espn_player_id TEXT NOT NULL,

    pga_player_id TEXT NOT NULL,

    first_season SMALLINT,

    last_season SMALLINT,

    events_matched INTEGER

);