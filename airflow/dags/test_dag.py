from datetime import datetime

from airflow.sdk import dag, task


@dag(
    dag_id="test_airflow_dag",
    schedule=None,
    start_date=datetime(2026, 1, 1),
    catchup=False,
    tags=["test"],
)
def test_airflow_pipeline():

    @task
    def say_hello() -> None:
        print("Airflow fonctionne correctement.")

    say_hello()


test_airflow_pipeline()