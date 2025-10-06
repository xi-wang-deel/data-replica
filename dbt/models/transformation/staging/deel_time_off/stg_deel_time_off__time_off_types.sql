-- stg_deel_time_off__time_off_types.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as ID,
        policy_id::string as policy_id,
        uid::varchar as uid,

        -- Strings
        name as time_off_type,
        description,

        -- Numerics

        -- Booleans
        allow_half_day as can_allow_half_day,
        allow_unpaid_time_off as can_allow_unpaid_time_off,
        require_description as requires_description,
        require_attachment as requires_attachment,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_time_off_stream', 'time_off_types') }}
    where "_meta/op" != 'd'
)

select *
from final
