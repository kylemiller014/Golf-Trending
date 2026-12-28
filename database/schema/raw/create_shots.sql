CREATE TABLE IF NOT EXISTS raw.shots (

    raw_record_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    ingestion_run_id UUID NOT NULL
        REFERENCES raw.ingestion_runs(ingestion_run_id),

    source_package TEXT NOT NULL DEFAULT 'golfastr',

    source_function TEXT NOT NULL DEFAULT 'load_shots',

    ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    tour_code TEXT NOT NULL,

    season SMALLINT NOT NULL,

    source_tournament_id TEXT NOT NULL,

    tournament_name TEXT,

    source_player_id TEXT NOT NULL,

    player_name TEXT,

    round_number SMALLINT NOT NULL,

    source_course_id TEXT,

    hole_number SMALLINT NOT NULL,

    hole_score SMALLINT,

    stroke_number SMALLINT NOT NULL,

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

    source_row_hash TEXT

);