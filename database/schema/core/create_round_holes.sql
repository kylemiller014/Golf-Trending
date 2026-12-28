CREATE TABLE IF NOT EXISTS core.round_holes (

    round_hole_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    tournament_key BIGINT NOT NULL
        REFERENCES core.tournaments(tournament_key),

    player_key BIGINT NOT NULL
        REFERENCES core.players(player_key),

    tournament_course_key BIGINT
        REFERENCES core.tournament_courses(tournament_course_key),

    round_number SMALLINT NOT NULL,

    hole_number SMALLINT NOT NULL,

    position INTEGER,

    par SMALLINT,

    score SMALLINT,

    score_type TEXT,

    win_prob DOUBLE PRECISION,

    win_prob_before DOUBLE PRECISION,

    wpa DOUBLE PRECISION,

    skill_rating DOUBLE PRECISION,

    hole_order_source TEXT,

    field_avg DOUBLE PRECISION,

    to_par SMALLINT,

    vs_field DOUBLE PRECISION,

    cume_to_par SMALLINT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()

);