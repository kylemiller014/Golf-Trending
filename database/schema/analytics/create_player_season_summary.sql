CREATE TABLE IF NOT EXISTS analytics.player_season_summary (

    player_season_summary_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    player_key BIGINT NOT NULL
        REFERENCES core.players(player_key),

    tour_code TEXT NOT NULL,

    season SMALLINT NOT NULL,

    tournaments_played INTEGER,

    wins INTEGER,

    top_5_finishes INTEGER,

    top_10_finishes INTEGER,

    top_25_finishes INTEGER,

    cuts_made INTEGER,

    cuts_missed INTEGER,

    made_cut_pct DOUBLE PRECISION,

    avg_finish DOUBLE PRECISION,

    best_finish INTEGER,

    worst_finish INTEGER,

    scoring_average DOUBLE PRECISION,

    avg_sg_total DOUBLE PRECISION,

    calculated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    metric_version TEXT NOT NULL DEFAULT 'v1'

);