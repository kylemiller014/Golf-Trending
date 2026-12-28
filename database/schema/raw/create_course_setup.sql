CREATE TABLE IF NOT EXISTS raw.course_setup (

    raw_record_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    ingestion_run_id UUID NOT NULL
        REFERENCES raw.ingestion_runs(ingestion_run_id),

    source_package TEXT NOT NULL DEFAULT 'golfastr',

    source_function TEXT NOT NULL DEFAULT 'load_course_setup',

    ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    tour_code TEXT NOT NULL,

    season SMALLINT NOT NULL,

    source_tournament_id TEXT NOT NULL,

    tournament_name TEXT,

    round_number SMALLINT NOT NULL,

    source_course_id TEXT,

    hole_number SMALLINT NOT NULL,

    par SMALLINT,

    yardage SMALLINT,

    pin_x DOUBLE PRECISION,

    pin_y DOUBLE PRECISION

);