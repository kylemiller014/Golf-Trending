CREATE TABLE IF NOT EXISTS raw.tournaments (

    raw_record_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    ingestion_run_id UUID NOT NULL
        REFERENCES raw.ingestion_runs(ingestion_run_id),

    source_package TEXT NOT NULL DEFAULT 'golfastr',

    source_function TEXT NOT NULL DEFAULT 'load_schedule',

    ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    tour_code TEXT NOT NULL,

    season SMALLINT NOT NULL,

    source_event_id TEXT NOT NULL,

    tournament_name TEXT NOT NULL,

    start_date DATE,

    end_date DATE

);