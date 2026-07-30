select
    (
        select max(extracted_at)
        from {{ source('raw', 'weather_api_responses') }}
    ) as last_weather_extraction,

    (
        select max(extracted_at)
        from {{ source('raw', 'transport_api_responses') }}
    ) as last_transport_extraction,

    (
        select count(*)
        from {{ source('raw', 'weather_api_responses') }}
    ) as weather_raw_response_count,

    (
        select count(*)
        from {{ source('raw', 'transport_api_responses') }}
    ) as transport_raw_response_count,

    (
        select count(*)
        from {{ ref('mart_weather_impact') }}
        where weather_condition is null
    ) as unmatched_weather_departures,

    (
        select count(*)
        from {{ ref('mart_weather_impact') }}
    ) as total_departures,

    round(
        100.0 * (
            select count(*)
            from {{ ref('mart_weather_impact') }}
            where weather_condition is not null
        )
        / nullif(
            (
                select count(*)
                from {{ ref('mart_weather_impact') }}
            ),
            0
        ),
        2
    ) as weather_match_rate_percent,

    (
        select
            max(departure_date) - min(departure_date) + 1
        from {{ ref('fct_transport_departures') }}
    ) as data_coverage_days