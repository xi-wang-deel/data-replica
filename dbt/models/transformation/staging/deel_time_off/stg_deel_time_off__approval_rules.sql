-- stg_deel_time_off__approval_rules.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id,
        time_off_type_id,
        uid,

        -- Strings
        description,

        -- Numerics
        min_tracking_unit_amount,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_time_off', 'approval_rules') }}
    where _fivetran_deleted = false
)

select *
from final
