FROM apache/airflow:3.3.0-python3.12

USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends git \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

USER airflow

RUN pip install --no-cache-dir \
    requests \
    pandas \
    pyarrow \
    psycopg[binary] \
    sqlalchemy \
    python-dotenv \
    tenacity \
    dbt-postgres \
    soda-postgres