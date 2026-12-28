CREATE TABLE IF NOT EXISTS core.tee_times (

    tee_time_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    tournament_key BIGINT NOT NULL
        REFERENCES core.tournaments(tournament_key),

    player_key BIGINT NOT NULL
        REFERENCES core.players(player_key),

    tournament_course_key BIGINT
        REFERENCES core.tournament_courses(tournament_course_key),

    round_number SMALLINT NOT NULL,

    group_number SMALLINT,

    tee_time TIMESTAMPTZ,

    timezone_name TEXT,

    starting_tee SMALLINT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()

);