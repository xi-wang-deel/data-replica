-- stg_deel_time_off__events.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as time_off_event_id,
        time_off_id::string as time_off_id,
        policy_id::string as policy_id,
        profile_id::string as profile_id,
        uid::string as uid,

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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_time_off_stream', 'events') }}
    where "_meta/op" != 'd'
)

select *
from final
