with transport as (

    select
        *,
        date_trunc(
            'hour',
            scheduled_departure_at
        ) as hour_timestamp

    from {{ ref('fct_transport_departures') }}

),

weather as (

    select
        *,
        date_trunc(
            'hour',
            observed_at
        ) as hour_timestamp

    from {{ ref('fct_hourly_weather') }}

)

select
    transport.departure_id,
    transport.city,
    transport.station,
    transport.destination,
    transport.operator_name,
    transport.service_name,
    transport.service_category,
    transport.scheduled_departure_at,
    transport.departure_date,
    transport.departure_hour,
    transport.day_of_week,
    transport.day_of_week_number,
    transport.time_period,
    transport.delay_minutes,
    transport.is_delayed,
    transport.delay_category,

    weather.temperature_celsius,
    weather.precipitation_mm,
    weather.wind_speed_kmh,
    weather.precipitation_category,
    weather.wind_category,
    weather.weather_condition

from transport

left join weather
    on transport.city_id = weather.city_id
    and transport.hour_timestamp = weather.hour_timestamp