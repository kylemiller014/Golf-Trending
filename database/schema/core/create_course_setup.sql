CREATE TABLE IF NOT EXISTS core.course_setup (

    course_setup_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    tournament_key BIGINT NOT NULL
        REFERENCES core.tournaments(tournament_key),

    tournament_course_key BIGINT
        REFERENCES core.tournament_courses(tournament_course_key),

    round_number SMALLINT NOT NULL,

    hole_number SMALLINT NOT NULL,

    par SMALLINT,

    yardage SMALLINT,

    pin_x DOUBLE PRECISION,

    pin_y DOUBLE PRECISION,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()

);