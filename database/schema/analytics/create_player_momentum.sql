CREATE TABLE IF NOT EXISTS analytics.player_momentum (

    player_momentum_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    player_key BIGINT NOT NULL
        REFERENCES core.players(player_key),

    target_tournament_key BIGINT
        REFERENCES core.tournaments(tournament_key),

    as_of_date DATE NOT NULL,

    metric_name TEXT NOT NULL,

    lookback_events SMALLINT NOT NULL,

    observations_count INTEGER,

    recent_average DOUBLE PRECISION,

    previous_average DOUBLE PRECISION,

    trend_slope DOUBLE PRECISION,

    trend_direction TEXT,

    momentum_score DOUBLE PRECISION,

    calculated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    metric_version TEXT NOT NULL DEFAULT 'v1'

);