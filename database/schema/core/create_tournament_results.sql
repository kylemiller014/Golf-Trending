CREATE TABLE IF NOT EXISTS core.tournament_results (

    tournament_result_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    tournament_key BIGINT NOT NULL
        REFERENCES core.tournaments(tournament_key),

    player_key BIGINT NOT NULL
        REFERENCES core.players(player_key),

    position INTEGER,

    total_score INTEGER,

    score_to_par_display TEXT,

    score_to_par_numeric SMALLINT,

    source_player_name TEXT,

    source_tournament_name TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()

);