CREATE TABLE IF NOT EXISTS analytics.player_form (

    player_form_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    player_key BIGINT NOT NULL
        REFERENCES core.players(player_key),

    target_tournament_key BIGINT
        REFERENCES core.tournaments(tournament_key),

    as_of_date DATE NOT NULL,

    lookback_events SMALLINT NOT NULL,

    events_included SMALLINT,

    avg_sg_total DOUBLE PRECISION,

    avg_sg_ott DOUBLE PRECISION,

    avg_sg_app DOUBLE PRECISION,

    avg_sg_arg DOUBLE PRECISION,

    avg_sg_putt DOUBLE PRECISION,

    avg_finish DOUBLE PRECISION,

    top_10_rate DOUBLE PRECISION,

    made_cut_rate DOUBLE PRECISION,

    form_score DOUBLE PRECISION,

    form_rank INTEGER,

    calculated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    metric_version TEXT NOT NULL DEFAULT 'v1'

);