CREATE TABLE IF NOT EXISTS analytics.player_course_history (

    player_course_history_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    player_key BIGINT NOT NULL
        REFERENCES core.players(player_key),

    course_key BIGINT
        REFERENCES core.courses(course_key),

    tournament_series_key BIGINT
        REFERENCES core.tournament_series(tournament_series_key),

    starts INTEGER,

    wins INTEGER,

    top_5_finishes INTEGER,

    top_10_finishes INTEGER,

    top_25_finishes INTEGER,

    cuts_made INTEGER,

    made_cut_pct DOUBLE PRECISION,

    avg_finish DOUBLE PRECISION,

    best_finish INTEGER,

    avg_sg_total DOUBLE PRECISION,

    avg_sg_app DOUBLE PRECISION,

    as_of_date DATE NOT NULL,

    calculated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    metric_version TEXT NOT NULL DEFAULT 'v1',

    CONSTRAINT chk_course_history_grain
        CHECK (
            (course_key IS NOT NULL AND tournament_series_key IS NULL)
            OR
            (course_key IS NULL AND tournament_series_key IS NOT NULL)
        )

);