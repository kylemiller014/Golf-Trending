CREATE TABLE IF NOT EXISTS core.tournament_series (

    tournament_series_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    tour_code TEXT NOT NULL,

    canonical_name TEXT NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()

);