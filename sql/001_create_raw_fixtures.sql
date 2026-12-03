CREATE SCHEMA IF NOT EXISTS raw;

CREATE TABLE raw.fixtures (
    fixture_id bigint PRIMARY KEY,
    payload jsonb NOT NULL,
    loaded_at timestamptz NOT NULL DEFAULT now()
);
