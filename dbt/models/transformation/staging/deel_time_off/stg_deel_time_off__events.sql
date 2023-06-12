-- stg_deel_time_off__events.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as time_off_event_id,
        time_off_id,
        policy_id,
        profile_id,
        uid,

        -- Strings
        type,
        description,
        tracking_period,

        -- Numerics
        amount as time_off_amount,

        -- Dates
        event_date,
        expiration_date,
        accrual_date,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_time_off', 'events') }}
    where _fivetran_deleted = false
)

select *
from final
