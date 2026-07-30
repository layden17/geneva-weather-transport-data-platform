from src.ingestion.transport import (
    fetch_transport,
    save_transport_raw,
)


def main() -> None:
    transport_data = fetch_transport()
    output_path = save_transport_raw(transport_data)

    print(
        f"Données transport enregistrées dans : {output_path}"
    )


if __name__ == "__main__":
    main()