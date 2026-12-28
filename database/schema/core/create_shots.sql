CREATE TABLE IF NOT EXISTS core.shots (

    shot_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    tournament_key BIGINT NOT NULL
        REFERENCES core.tournaments(tournament_key),

    player_key BIGINT NOT NULL
        REFERENCES core.players(player_key),

    tournament_course_key BIGINT
        REFERENCES core.tournament_courses(tournament_course_key),

    round_number SMALLINT NOT NULL,

    hole_number SMALLINT NOT NULL,

    stroke_number SMALLINT NOT NULL,

    hole_score SMALLINT,

    stroke_type TEXT,

    final_stroke BOOLEAN,

    distance DOUBLE PRECISION,

    distance_remaining DOUBLE PRECISION,

    from_location TEXT,

    to_location TEXT,

    from_code TEXT,

    to_code TEXT,

    play_by_play TEXT,

    from_x DOUBLE PRECISION,

    from_y DOUBLE PRECISION,

    to_x DOUBLE PRECISION,

    to_y DOUBLE PRECISION,

    club_speed DOUBLE PRECISION,

    ball_speed DOUBLE PRECISION,

    smash_factor DOUBLE PRECISION,

    spin_rate DOUBLE PRECISION,

    spin_axis DOUBLE PRECISION,

    launch_angle DOUBLE PRECISION,

    launch_direction DOUBLE PRECISION,

    apex_height DOUBLE PRECISION,

    apex_range DOUBLE PRECISION,

    apex_side DOUBLE PRECISION,

    flight_time DOUBLE PRECISION,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()

);