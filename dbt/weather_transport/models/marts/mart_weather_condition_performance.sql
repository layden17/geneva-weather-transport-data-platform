select
    weather_condition,
    precipitation_category,
    wind_category,

    count(*) as total_departures,

    count(*) filter (
        where is_delayed = true
    ) as delayed_departures,

    round(
        avg(delay_minutes),
        2
    ) as average_delay_minutes,

    round(
        100.0
        * count(*) filter (where is_delayed = true)
        / nullif(count(*), 0),
        2
    ) as delay_rate_percent

from {{ ref('mart_weather_impact') }}

where weather_condition is not null

group by
    weather_condition,
    precipitation_category,
    wind_category