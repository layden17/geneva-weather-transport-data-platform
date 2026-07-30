select
    destination,
    operator_name,
    service_category,

    count(*) as total_departures,

    count(*) filter (
        where is_delayed = true
    ) as delayed_departures,

    round(
        avg(delay_minutes),
        2
    ) as average_delay_minutes,

    max(delay_minutes) as maximum_delay_minutes,

    round(
        100.0
        * count(*) filter (where is_delayed = true)
        / nullif(count(*), 0),
        2
    ) as delay_rate_percent,

    round(
        100.0
        * sum(on_time_flag)
        / nullif(count(*), 0),
        2
    ) as on_time_rate_percent

from {{ ref('fct_transport_departures') }}

group by
    destination,
    operator_name,
    service_category