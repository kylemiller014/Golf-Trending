CREATE TABLE IF NOT EXISTS core.tournament_courses (

    tournament_course_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    tournament_key BIGINT NOT NULL
        REFERENCES core.tournaments(tournament_key),

    course_key BIGINT
        REFERENCES core.courses(course_key),

    source_course_id TEXT,

    course_name_at_event TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()

);