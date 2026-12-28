CREATE TABLE IF NOT EXISTS analytics.tournament_field_strength (

    tournament_field_strength_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    tournament_key BIGINT NOT NULL
        REFERENCES core.tournaments(tournament_key),

    as_of_date DATE NOT NULL,

    field_size INTEGER,

    avg_sg_total DOUBLE PRECISION,

    median_sg_total DOUBLE PRECISION,

    top_50_player_count INTEGER,

    field_strength_score DOUBLE PRECISION,

    field_strength_percentile DOUBLE PRECISION,

    calculated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    metric_version TEXT NOT NULL DEFAULT 'v1'

);