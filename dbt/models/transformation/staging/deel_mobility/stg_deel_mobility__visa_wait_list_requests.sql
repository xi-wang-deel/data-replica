--stg_deel_mobility__visa_wait_list_requests.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with source as (
    select
        * exclude (details),
        parse_json(details) as details
    from {{ source('deel_mobility_stream', 'visa_wait_list_requests') }}
    where "_meta/op" != 'd'
),

final as (
    select
        --ids
        id as visa_wait_list_request_id,
        profile_id,

        --strings
        details['email']::string as email,
        details['firstName']::string as first_name,
        details['lastName']::string as last_name,
        details['nationality']::string as nationality,
        work_country,

        --numerics

        --dates
        start_date,

        --timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,

        --semi-structured
        details

    from source

)

select *
from final
