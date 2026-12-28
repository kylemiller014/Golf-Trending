CREATE TABLE IF NOT EXISTS core.players (

    player_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    canonical_name TEXT NOT NULL,

    country_code TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()

);