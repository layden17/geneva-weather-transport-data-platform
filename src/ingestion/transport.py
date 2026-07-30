from datetime import datetime, timezone
from pathlib import Path
import json
import os

import requests


def fetch_transport() -> dict:
    url = "https://transport.opendata.ch/v1/stationboard"

    params = {
        "station": "Geneve",
        "limit": 100,
    }

    response = requests.get(
        url,
        params=params,
        timeout=30,
    )

    response.raise_for_status()

    data = response.json()

    data["_metadata"] = {
        "city": "Geneva",
        "station": "Geneve",
        "source": "transport_opendata_ch",
        "extracted_at": datetime.now(timezone.utc).isoformat(),
    }

    return data


def save_transport_raw(data: dict) -> Path:
    extraction_time = datetime.now(timezone.utc)

    data_root = Path(os.getenv("DATA_ROOT", "data"))

    folder = (
        data_root
        / "raw"
        / "transport"
        / extraction_time.strftime("%Y/%m/%d")
    )

    folder.mkdir(parents=True, exist_ok=True)

    filename = (
        "geneva_"
        f"{extraction_time.strftime('%Y%m%dT%H%M%SZ')}.json"
    )

    output_path = folder / filename

    with output_path.open("w", encoding="utf-8") as file:
        json.dump(
            data,
            file,
            ensure_ascii=False,
            indent=2,
        )

    return output_path