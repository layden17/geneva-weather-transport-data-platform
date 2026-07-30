# Geneva Weather & Transport Data Platform

![Python](https://img.shields.io/badge/Python-3.12-blue)
![Apache Airflow](https://img.shields.io/badge/Apache%20Airflow-3.3-017CEE)
![dbt](https://img.shields.io/badge/dbt-1.12-FF694B)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-336791)
![Metabase](https://img.shields.io/badge/Metabase-Analytics-509EE3)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED)

End-to-end data engineering platform that collects weather and public transport data for Geneva, orchestrates ingestion with Apache Airflow, stores raw data in PostgreSQL, transforms it with dbt, and exposes business-ready analytics in Metabase.

![Executive Overview](docs/images/metabase-executive.png)

## Project Overview

This project demonstrates a complete modern data stack running locally with Docker Compose.

The pipeline automatically:

1. retrieves hourly weather forecasts for Geneva from Open-Meteo;
2. retrieves public transport departure data from transport.opendata.ch;
3. stores raw API responses in PostgreSQL;
4. cleans, deduplicates and enriches the data with dbt;
5. runs automated data-quality tests;
6. builds analytical marts;
7. publishes interactive dashboards in Metabase.

## Business Objectives

The platform is designed to answer questions such as:

- How many departures are processed over time?
- What is the overall on-time performance?
- Which destinations and operators experience the most delays?
- At what hours are delays most frequent?
- How do precipitation and wind relate to transport delays?
- How fresh and complete is the data pipeline?

## Architecture

![Project Architecture](docs/images/architecture.png)

```text
Open-Meteo API ─────────┐
                        ├── Apache Airflow
Transport API ──────────┘
                                │
                                ▼
                         PostgreSQL raw
                                │
                                ▼
                           dbt staging
                                │
                                ▼
                            dbt marts
                                │
                                ▼
                             Metabase
```

All services are containerized and orchestrated with Docker Compose.

## Technology Stack

| Layer | Technology |
|---|---|
| Ingestion | Python, Requests |
| Orchestration | Apache Airflow |
| Storage | PostgreSQL 16 |
| Transformation | dbt |
| Analytics | Metabase |
| Infrastructure | Docker Compose |
| Data sources | Open-Meteo, transport.opendata.ch |

## Repository Structure

```text
modern-data-stack-airflow-dbt/
├── airflow/
│   ├── dags/
│   │   └── weather_transport_pipeline.py
│   └── config/
├── dbt/
│   └── weather_transport/
│       ├── macros/
│       ├── models/
│       │   ├── staging/
│       │   └── marts/
│       ├── dbt_project.yml
│       └── profiles.yml
├── src/
│   ├── ingestion/
│   │   ├── weather.py
│   │   └── transport.py
│   ├── loading/
│   │   └── postgres.py
│   └── database.py
├── docs/
│   ├── images/
│   └── exports/
├── data/
├── docker-compose.yml
├── .env.example
├── .gitignore
├── requirements.txt
└── README.md
```

## Airflow Orchestration

The DAG runs every hour and executes two ingestion tasks in parallel before launching dbt.

```text
extract_weather ─────┐
                     ├── run_dbt
extract_transport ───┘
```

![Airflow DAG](docs/images/airflow-dag.png)

The pipeline includes retry handling for temporary API failures such as HTTP 503 responses.

## Data Layers

### Raw layer

- `raw.weather_api_responses`
- `raw.transport_api_responses`

Raw JSON payloads are stored with metadata and idempotent business keys.

### Staging layer

- `staging.stg_weather`
- `staging.stg_transport_departures`

The staging layer:

- expands nested JSON structures;
- standardizes timestamps;
- deduplicates weather observations;
- prepares clean transport departures.

### Analytics layer

Main analytical models include:

- `analytics.fct_hourly_weather`
- `analytics.fct_transport_departures`
- `analytics.mart_executive_summary`
- `analytics.mart_transport_hourly_performance`
- `analytics.mart_destination_performance`
- `analytics.mart_operator_performance`
- `analytics.mart_weather_impact`
- `analytics.mart_weather_condition_performance`
- `analytics.mart_weather_transport_hourly`
- `analytics.mart_data_quality`

## dbt Transformations and Tests

The project includes:

- source tests;
- `not_null` tests;
- uniqueness tests;
- weather deduplication;
- transport enrichment;
- business marts;
- data-quality monitoring.

![dbt Build](docs/images/dbt-build.png)

Latest build result:

```text
PASS=36
WARN=0
ERROR=0
SKIP=0
```

## Metabase Dashboards

### Executive Overview

High-level view of activity, punctuality, delay rate, major delays and destination coverage.

![Executive Overview](docs/images/metabase-executive.png)

[View full Executive Overview PDF](docs/exports/metabase-executive.pdf)

### Transport Performance

Operational analysis by day, hour, destination and operator.

![Transport Performance](docs/images/metabase-transport.png)

[View full Transport Performance PDF](docs/exports/metabase-transport.pdf)

### Weather Impact

Analysis of weather exposure, precipitation, wind and their relationship with delays.

![Weather Impact](docs/images/metabase-weather.png)

[View full Weather Impact PDF](docs/exports/metabase-weather.pdf)

### Data Quality

Monitoring of extraction freshness, raw ingestion volumes, weather matching and data coverage.

![Data Quality](docs/images/metabase-data-quality.png)

[View full Data Quality PDF](docs/exports/metabase-data-quality.pdf)

## Main Metrics

- total departures;
- delayed departures;
- on-time performance;
- delay rate;
- average delay;
- major delays;
- departures by time period;
- operator performance;
- destination performance;
- weather match rate;
- unmatched weather departures;
- latest extraction timestamps;
- data coverage in days.

## Key Engineering Features

- fully containerized local data platform;
- hourly Airflow scheduling;
- parallel API ingestion tasks;
- retry handling for temporary API outages;
- idempotent raw-data loading;
- layered raw, staging and analytics architecture;
- automated dbt tests;
- reusable analytical marts;
- data-quality monitoring;
- interactive Metabase dashboards.

## Run the Project

### 1. Clone the repository

```bash
git clone https://github.com/layden17/geneva-weather-transport-data-platform.git
cd geneva-weather-transport-data-platform
```

### 2. Create the environment file

```bash
cp .env.example .env
```

Update the values in `.env` if needed.

### 3. Start the services

```bash
docker compose --env-file .env up -d
```

### 4. Open the applications

```text
Airflow:  http://localhost:8080
Metabase: http://localhost:3000
```

### 5. Run dbt manually

```bash
docker compose --env-file .env exec airflow-scheduler bash
cd /opt/airflow/project/dbt/weather_transport
dbt build --profiles-dir .
```

## Data Sources

- Open-Meteo API for Geneva hourly weather data;
- transport.opendata.ch for Geneva public transport departures.

## Project Challenges

During development, the project required solving several real-world data engineering issues:

- temporary API outages returning HTTP 503;
- retry configuration at both HTTP and Airflow levels;
- missing metadata in weather payloads;
- JSONB array expansion in PostgreSQL;
- duplicate forecast observations across ingestion runs;
- dbt schema naming;
- data-model testing;
- dashboard metric consistency.

## Future Improvements

- collect several months of historical data;
- add dbt source freshness tests;
- implement alerting for failed pipelines;
- add GitHub Actions for CI;
- deploy to a cloud environment;
- migrate large fact tables to incremental dbt models;
- add anomaly detection for unusual delay patterns;
- publish a hosted dashboard demo.

## Author

Data Engineering portfolio project built with Python, Apache Airflow, dbt, PostgreSQL, Docker and Metabase.
