CREATE TABLE IF NOT EXISTS core.tournaments (

    tournament_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    tournament_series_key BIGINT
        REFERENCES core.tournament_series(tournament_series_key),

    tour_code TEXT NOT NULL,

    season SMALLINT NOT NULL,

    tournament_name TEXT NOT NULL,

    start_date DATE,

    end_date DATE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_tournament_dates
        CHECK (
            end_date IS NULL
            OR start_date IS NULL
            OR end_date >= start_date
        )

);