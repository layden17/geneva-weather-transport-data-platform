from src.ingestion.weather import fetch_weather, save_weather_raw


def main() -> None:
    weather_data = fetch_weather()
    output_path = save_weather_raw(weather_data)

    print(f"Données météo enregistrées dans : {output_path}")


if __name__ == "__main__":
    main()