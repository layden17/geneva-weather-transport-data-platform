from datetime import datetime
import hashlib
import json

from src.database import get_connection


def create_business_key(*parts: str) -> str:
    value = "|".join(parts)

    return hashlib.sha256(
        value.encode("utf-8")
    ).hexdigest()


def load_weather_payload(data: dict) -> None:
    metadata = data["_metadata"]

    business_key = create_business_key(
        metadata["source"],
        metadata["city"],
        metadata["extracted_at"],
    )

    query = """
        INSERT INTO raw.weather_api_responses (
            business_key,
            city,
            extracted_at,
            source,
            payload
        )
        VALUES (%s, %s, %s, %s, %s::jsonb)
        ON CONFLICT (business_key) DO NOTHING;
    """

    with get_connection() as connection:
        with connection.cursor() as cursor:
            cursor.execute(
                query,
                (
                    business_key,
                    metadata["city"],
                    datetime.fromisoformat(
                        metadata["extracted_at"]
                    ),
                    metadata["source"],
                    json.dumps(data),
                ),
            )


def load_transport_payload(data: dict) -> None:
    metadata = data["_metadata"]

    business_key = create_business_key(
        metadata["source"],
        metadata["city"],
        metadata["station"],
        metadata["extracted_at"],
    )

    query = """
        INSERT INTO raw.transport_api_responses (
            business_key,
            city,
            station,
            extracted_at,
            source,
            payload
        )
        VALUES (%s, %s, %s, %s, %s, %s::jsonb)
        ON CONFLICT (business_key) DO NOTHING;
    """

    with get_connection() as connection:
        with connection.cursor() as cursor:
            cursor.execute(
                query,
                (
                    business_key,
                    metadata["city"],
                    metadata["station"],
                    datetime.fromisoformat(
                        metadata["extracted_at"]
                    ),
                    metadata["source"],
                    json.dumps(data),
                ),
            )