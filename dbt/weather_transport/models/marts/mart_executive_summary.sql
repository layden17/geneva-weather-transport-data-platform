select
    count(*) as total_departures,

    count(*) filter (
        where is_delayed = true
    ) as delayed_departures,

    count(*) filter (
        where delay_category = 'Major delay'
    ) as major_delays,

    round(
        avg(delay_minutes),
        2
    ) as average_delay_minutes,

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
    ) as on_time_rate_percent,

    count(distinct destination) as destination_count,

    count(distinct service_name) as service_count

from {{ ref('fct_transport_departures') }}