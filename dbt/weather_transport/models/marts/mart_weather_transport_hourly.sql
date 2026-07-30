with weather as (

    select
        city_id,
        city,
        date_trunc('hour', observed_at) as hour_timestamp,
        avg(temperature_celsius) as avg_temperature_celsius,
        avg(precipitation_mm) as avg_precipitation_mm,
        avg(wind_speed_kmh) as avg_wind_speed_kmh

    from {{ ref('fct_hourly_weather') }}

    group by
        city_id,
        city,
        date_trunc('hour', observed_at)

),

transport as (

    select
        city_id,
        city,
        date_trunc(
            'hour',
            scheduled_departure_at
        ) as hour_timestamp,

        count(*) as departure_count,
        avg(delay_minutes) as avg_delay_minutes,

        count(*) filter (
            where delay_minutes > 0
        ) as delayed_departure_count,

        count(*) filter (
            where delay_minutes > 15
        ) as major_delay_count

    from {{ ref('fct_transport_departures') }}

    group by
        city_id,
        city,
        date_trunc('hour', scheduled_departure_at)

)

select
    weather.city_id,
    weather.city,
    weather.hour_timestamp,
    weather.avg_temperature_celsius,
    weather.avg_precipitation_mm,
    weather.avg_wind_speed_kmh,

    coalesce(
        transport.departure_count,
        0
    ) as departure_count,

    coalesce(
        transport.avg_delay_minutes,
        0
    ) as avg_delay_minutes,

    coalesce(
        transport.delayed_departure_count,
        0
    ) as delayed_departure_count,

    coalesce(
        transport.major_delay_count,
        0
    ) as major_delay_count,

    case
        when coalesce(transport.departure_count, 0) = 0
            then 0
        else
            transport.delayed_departure_count::numeric
            / transport.departure_count
    end as delay_rate

from weather

left join transport
    on weather.city_id = transport.city_id
    and weather.hour_timestamp = transport.hour_timestamp