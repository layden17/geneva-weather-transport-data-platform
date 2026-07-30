with source_data as (

    select
        business_key,
        city,
        station,
        extracted_at,
        payload
    from {{ source('raw', 'transport_api_responses') }}

),

departures as (

    select
        source_data.business_key,
        source_data.city,
        source_data.station,
        source_data.extracted_at,
        departure.value as departure_json

    from source_data

    cross join lateral jsonb_array_elements(
        source_data.payload -> 'stationboard'
    ) as departure(value)

)

select
    md5(
        business_key
        || '|'
        || coalesce(departure_json ->> 'name', '')
        || '|'
        || coalesce(
            departure_json -> 'stop' ->> 'departure',
            ''
        )
    ) as departure_id,

    city,
    station,

    departure_json ->> 'name' as service_name,
    departure_json ->> 'category' as service_category,
    departure_json ->> 'number' as service_number,
    departure_json ->> 'operator' as operator_name,
    departure_json ->> 'to' as destination,

    nullif(
        departure_json -> 'stop' ->> 'departure',
        ''
    )::timestamptz as scheduled_departure_at,

    nullif(
        departure_json -> 'stop' ->> 'delay',
        ''
    )::integer as delay_minutes,

    extracted_at

from departures