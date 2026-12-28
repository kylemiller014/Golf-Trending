CREATE TABLE IF NOT EXISTS raw.event_id_map (

    raw_record_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    ingestion_run_id UUID NOT NULL
        REFERENCES raw.ingestion_runs(ingestion_run_id),

    source_package TEXT NOT NULL DEFAULT 'golfastr',

    source_function TEXT NOT NULL DEFAULT 'load_event_ids',

    ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    tour_code TEXT NOT NULL DEFAULT 'PGA',

    espn_tournament_id TEXT NOT NULL,

    pga_tournament_id TEXT NOT NULL,

    season SMALLINT NOT NULL,

    tournament_name TEXT,

    pga_tournament_name TEXT,

    start_date DATE,

    field_overlap DOUBLE PRECISION

);