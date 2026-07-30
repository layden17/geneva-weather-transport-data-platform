from datetime import datetime, timezone
from pathlib import Path
import json
import os

import requests
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry

def fetch_weather() -> dict:
    params = {
        "latitude": 46.2044,
        "longitude": 6.1432,
        "hourly": "temperature_2m,precipitation,wind_speed_10m",
        "timezone": "Europe/Zurich",
        "forecast_days": 2,
    }

    retry_strategy = Retry(
        total=4,
        connect=4,
        read=4,
        status=4,
        backoff_factor=2,
        status_forcelist=[429, 500, 502, 503, 504],
        allowed_methods=["GET"],
        raise_on_status=False,
    )

    adapter = HTTPAdapter(max_retries=retry_strategy)

    with requests.Session() as session:
        session.mount("https://", adapter)
        session.mount("http://", adapter)

        response = session.get(
            "https://api.open-meteo.com/v1/forecast",
            params=params,
            timeout=30,
        )

        response.raise_for_status()
        weather_data = response.json()

    if "hourly" not in weather_data:
        raise ValueError(
            f"Open-Meteo response does not contain hourly data: {weather_data}"
        )

    weather_data["_metadata"] = {
        "source": "open-meteo",
        "city": "Geneva",
        "extracted_at": datetime.now(timezone.utc).isoformat(),
    }

    return weather_data

def save_weather_raw(data: dict) -> Path:
    extraction_time = datetime.now(timezone.utc)

    data_root = Path(os.getenv("DATA_ROOT", "data"))

    folder = (
        data_root
        / "raw"
        / "weather"
        / extraction_time.strftime("%Y/%m/%d")
    )

    folder.mkdir(parents=True, exist_ok=True)

    filename = (
        "geneva_"
        f"{extraction_time.strftime('%Y%m%dT%H%M%SZ')}.json"
    )

    output_path = folder / filename

    with output_path.open("w", encoding="utf-8") as file:
        json.dump(data, file, ensure_ascii=False, indent=2)

    return output_path