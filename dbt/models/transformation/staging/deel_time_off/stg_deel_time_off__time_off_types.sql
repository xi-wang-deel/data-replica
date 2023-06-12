-- stg_deel_time_off__time_off_types.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id,
        policy_id,
        uid,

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
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_time_off', 'time_off_types') }}
    where _fivetran_deleted = false
)

select *
from final
