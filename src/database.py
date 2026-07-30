import os

import psycopg


def get_connection() -> psycopg.Connection:
    return psycopg.connect(
        host=os.getenv("POSTGRES_HOST", "localhost"),
        port=os.getenv("POSTGRES_PORT", "5433"),
        dbname=os.getenv("POSTGRES_DB", "weather_transport"),
        user=os.getenv("POSTGRES_USER", "data_user"),
        password=os.getenv("POSTGRES_PASSWORD"),
    )