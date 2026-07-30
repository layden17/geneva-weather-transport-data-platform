from datetime import datetime, timedelta

from airflow.sdk import dag, task


@dag(
    dag_id="weather_transport_daily_pipeline",
    description="Geneva weather and transport analytics pipeline",
    schedule="0 * * * *",
    start_date=datetime(2026, 1, 1),
    catchup=False,
    max_active_runs=1,
    tags=["weather", "transport", "dbt"],
)
def weather_transport_pipeline():

    @task(
    retries=3,
    retry_delay=timedelta(minutes=2),
    )
    def extract_weather() -> str:
        from src.ingestion.weather import fetch_weather, save_weather_raw
        from src.loading.postgres import load_weather_payload

        weather_data = fetch_weather()
        output_path = save_weather_raw(weather_data)
        load_weather_payload(weather_data)

        return str(output_path)

    @task(
    retries=3,
    retry_delay=timedelta(minutes=2),
    )
    def extract_transport() -> str:
        from src.ingestion.transport import fetch_transport, save_transport_raw
        from src.loading.postgres import load_transport_payload

        transport_data = fetch_transport()
        output_path = save_transport_raw(transport_data)
        load_transport_payload(transport_data)

        return str(output_path)

    @task.bash
    def run_dbt() -> str:
        return """
        cd /opt/airflow/project/dbt/weather_transport &&
        dbt build --profiles-dir .
        """

    weather_task = extract_weather()
    transport_task = extract_transport()
    dbt_task = run_dbt()

    [weather_task, transport_task] >> dbt_task


weather_transport_pipeline()