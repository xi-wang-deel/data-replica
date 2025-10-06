-- stg_roots_engage_ninja__pto_day.sql

{{ config(
    materialized = 'view',
    schema = 'roots_engage_ninja',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as engage_ninja_pto_day_id,
        pto_request_id as engage_ninja_pto_request_id,
        uuid,

        -- Strings
        local_timezone,

        -- Numerics
        hours,
        adjusted_hours,

        -- Booleans

        -- Dates
        date as pto_date,

        -- Timestamps
        personal_start_time as personal_start_time_at,
        personal_end_time as personal_end_time_at,
        created_at,
        _fivetran_synced
    from {{ source('engage_ninja', 'ninja_ptoday') }}
    where _fivetran_deleted = FALSE
)

select *
from final
