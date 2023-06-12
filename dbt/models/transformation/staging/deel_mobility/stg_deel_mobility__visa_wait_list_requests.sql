--stg_deel_mobility__visa_wait_list_requests.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with final as (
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
        created_at,
        updated_at,
        _fivetran_synced,

        --semi-structured
        details

    from {{ source('deel_mobility', 'visa_wait_list_requests') }}
    where _fivetran_deleted = false
)

select *
from final
