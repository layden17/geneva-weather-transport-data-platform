from dataclasses import dataclass


@dataclass(frozen=True)
class City:
    name: str
    country: str
    latitude: float
    longitude: float
    station: str


CITIES = [
    City(
        name="Geneva",
        country="Switzerland",
        latitude=46.2044,
        longitude=6.1432,
        station="Geneve",
    ),
    City(
        name="Zurich",
        country="Switzerland",
        latitude=47.3769,
        longitude=8.5417,
        station="Zurich HB",
    ),
    City(
        name="Lausanne",
        country="Switzerland",
        latitude=46.5197,
        longitude=6.6323,
        station="Lausanne",
    ),
]