CREATE TABLE IF NOT EXISTS core.player_external_ids (

    player_external_id_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    player_key BIGINT NOT NULL
        REFERENCES core.players(player_key),

    source_system TEXT NOT NULL,

    external_player_id TEXT NOT NULL,

    valid_from_season SMALLINT,

    valid_to_season SMALLINT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_player_external_id
        UNIQUE (source_system, external_player_id)

);