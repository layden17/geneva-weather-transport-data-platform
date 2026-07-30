select
    departure_id,
    md5(city) as city_id,
    city,
    station,
    service_name,
    service_category,
    service_number,
    operator_name,
    destination,
    scheduled_departure_at,

    scheduled_departure_at::date as departure_date,

    extract(
        hour from scheduled_departure_at
    )::integer as departure_hour,

    extract(
        isodow from scheduled_departure_at
    )::integer as day_of_week_number,

    trim(
        to_char(scheduled_departure_at, 'Day')
    ) as day_of_week,

    case
        when extract(hour from scheduled_departure_at) between 6 and 9
            then 'Morning peak'

        when extract(hour from scheduled_departure_at) between 10 and 15
            then 'Midday'

        when extract(hour from scheduled_departure_at) between 16 and 19
            then 'Evening peak'

        else 'Off-peak'
    end as time_period,

    coalesce(delay_minutes, 0) as delay_minutes,

    case
        when coalesce(delay_minutes, 0) = 0
            then false
        else true
    end as is_delayed,

    case
        when coalesce(delay_minutes, 0) = 0
            then 'On time'

        when delay_minutes <= 5
            then 'Minor delay'

        when delay_minutes <= 15
            then 'Moderate delay'

        else 'Major delay'
    end as delay_category,

    case
        when coalesce(delay_minutes, 0) = 0
            then 1
        else 0
    end as on_time_flag,

    extracted_at

from {{ ref('stg_transport_departures') }}

where scheduled_departure_at is not null