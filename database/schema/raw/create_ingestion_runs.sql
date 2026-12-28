CREATE TABLE IF NOT EXISTS raw.ingestion_runs (

    ingestion_run_id UUID PRIMARY KEY,

    started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    finished_at TIMESTAMPTZ,

    status TEXT NOT NULL DEFAULT 'running',

    golfastr_version TEXT,

    season_start SMALLINT,

    season_end SMALLINT,

    notes TEXT,

    error_message TEXT,

    CONSTRAINT chk_ingestion_status
        CHECK (status IN ('running', 'succeeded', 'failed')),

    CONSTRAINT chk_ingestion_seasons
        CHECK (
            season_start IS NULL
            OR season_end IS NULL
            OR season_start <= season_end
        )

);