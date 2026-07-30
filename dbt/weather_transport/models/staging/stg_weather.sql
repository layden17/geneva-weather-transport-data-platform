with weather_expanded as (

    select
        md5(
            source.business_key
            || weather_time.value
        ) as weather_record_id,

        source.business_key,
        source.city,
        source.extracted_at,

        weather_time.value::timestamp as observed_at,

        (
            source.payload
            -> 'hourly'
            -> 'temperature_2m'
            ->> ((weather_time.ordinality - 1)::integer)
        )::numeric as temperature_celsius,

        (
            source.payload
            -> 'hourly'
            -> 'precipitation'
            ->> ((weather_time.ordinality - 1)::integer)
        )::numeric as precipitation_mm,

        (
            source.payload
            -> 'hourly'
            -> 'wind_speed_10m'
            ->> ((weather_time.ordinality - 1)::integer)
        )::numeric as wind_speed_kmh

    from {{ source('raw', 'weather_api_responses') }} as source

    cross join lateral jsonb_array_elements_text(
        source.payload -> 'hourly' -> 'time'
    ) with ordinality as weather_time(value, ordinality)

),

ranked_weather as (

    select
        *,
        row_number() over (
            partition by city, observed_at
            order by extracted_at desc
        ) as row_number_latest

    from weather_expanded

)

select
    weather_record_id,
    business_key,
    city,
    extracted_at,
    observed_at,
    temperature_celsius,
    precipitation_mm,
    wind_speed_kmh

from ranked_weather

where row_number_latest = 1