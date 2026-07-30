select
    weather_record_id,
    md5(city) as city_id,
    city,
    observed_at,
    observed_at::date as observed_date,

    extract(
        hour from observed_at
    )::integer as observed_hour,

    trim(
        to_char(observed_at, 'Day')
    ) as day_of_week,

    temperature_celsius,
    precipitation_mm,
    wind_speed_kmh,

    case
        when precipitation_mm = 0
            then 'Dry'

        when precipitation_mm < 2.5
            then 'Light rain'

        when precipitation_mm < 7.5
            then 'Moderate rain'

        else 'Heavy rain'
    end as precipitation_category,

    case
        when wind_speed_kmh < 10
            then 'Low wind'

        when wind_speed_kmh < 25
            then 'Moderate wind'

        else 'Strong wind'
    end as wind_category,

    case
        when precipitation_mm >= 7.5
            or wind_speed_kmh >= 25
            then 'Adverse weather'

        when precipitation_mm > 0
            or wind_speed_kmh >= 10
            then 'Degraded weather'

        else 'Normal weather'
    end as weather_condition

from {{ ref('stg_weather') }}