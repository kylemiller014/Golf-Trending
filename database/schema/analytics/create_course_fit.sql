CREATE TABLE IF NOT EXISTS analytics.course_fit (

    course_fit_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    player_key BIGINT NOT NULL
        REFERENCES core.players(player_key),

    target_tournament_key BIGINT NOT NULL
        REFERENCES core.tournaments(tournament_key),

    as_of_date DATE NOT NULL,

    driving_fit_score DOUBLE PRECISION,

    approach_fit_score DOUBLE PRECISION,

    short_game_fit_score DOUBLE PRECISION,

    putting_fit_score DOUBLE PRECISION,

    consistency_fit_score DOUBLE PRECISION,

    overall_fit_score DOUBLE PRECISION,

    fit_rank INTEGER,

    calculated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    metric_version TEXT NOT NULL DEFAULT 'v1'

);