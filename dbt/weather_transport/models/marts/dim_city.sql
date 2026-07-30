with cities as (

    select distinct city
    from {{ ref('stg_weather') }}

    union

    select distinct city
    from {{ ref('stg_transport_departures') }}

)

select
    md5(city) as city_id,
    city

from cities