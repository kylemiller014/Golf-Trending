CREATE TABLE IF NOT EXISTS core.tournament_external_ids (

    tournament_external_id_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    tournament_key BIGINT NOT NULL
        REFERENCES core.tournaments(tournament_key),

    source_system TEXT NOT NULL,

    external_tournament_id TEXT NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()

);