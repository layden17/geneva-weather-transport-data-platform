CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS analytics;

CREATE TABLE IF NOT EXISTS raw.weather_api_responses (
    ingestion_id BIGSERIAL PRIMARY KEY,
    business_key TEXT NOT NULL UNIQUE,
    city TEXT NOT NULL,
    extracted_at TIMESTAMPTZ NOT NULL,
    source TEXT NOT NULL,
    payload JSONB NOT NULL,
    loaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS raw.transport_api_responses (
    ingestion_id BIGSERIAL PRIMARY KEY,
    business_key TEXT NOT NULL UNIQUE,
    city TEXT NOT NULL,
    station TEXT NOT NULL,
    extracted_at TIMESTAMPTZ NOT NULL,
    source TEXT NOT NULL,
    payload JSONB NOT NULL,
    loaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_weather_extracted_at
    ON raw.weather_api_responses (extracted_at);

CREATE INDEX IF NOT EXISTS idx_transport_extracted_at
    ON raw.transport_api_responses (extracted_at);