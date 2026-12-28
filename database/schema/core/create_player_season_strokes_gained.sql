CREATE TABLE IF NOT EXISTS core.player_season_strokes_gained (

    player_season_sg_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    player_key BIGINT NOT NULL
        REFERENCES core.players(player_key),

    tour_code TEXT NOT NULL,

    season SMALLINT NOT NULL,

    country_code TEXT,

    sg_putt DOUBLE PRECISION,

    sg_arg DOUBLE PRECISION,

    sg_app DOUBLE PRECISION,

    sg_ott DOUBLE PRECISION,

    sg_t2g DOUBLE PRECISION,

    sg_total DOUBLE PRECISION,

    rounds INTEGER,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_player_season_sg
        UNIQUE (player_key, tour_code, season)

);