CREATE TABLE IF NOT EXISTS analytics.player_round_strokes_gained (

    player_round_sg_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    tournament_key BIGINT NOT NULL
        REFERENCES core.tournaments(tournament_key),

    player_key BIGINT NOT NULL
        REFERENCES core.players(player_key),

    round_number SMALLINT NOT NULL,

    rounds_included INTEGER DEFAULT 1,

    sg_ott DOUBLE PRECISION,

    sg_app DOUBLE PRECISION,

    sg_arg DOUBLE PRECISION,

    sg_putt DOUBLE PRECISION,

    sg_t2g DOUBLE PRECISION,

    sg_total DOUBLE PRECISION,

    calculated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    metric_version TEXT NOT NULL DEFAULT 'v1'

);