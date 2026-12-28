CREATE TABLE IF NOT EXISTS core.courses (

    course_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    canonical_name TEXT,

    city TEXT,

    region TEXT,

    country_code TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()

);