-- stg_deel_public__withdraw_method.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as withdraw_method_id,
        user_id as profile_id,
        null::number as integration_id,

        -- Strings
        payment_method,
        status,

        -- Numerics

        -- Booleans
        is_default,
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        deleted_at::timestamp_tz as deleted_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        payload
    from {{ source('deel_public_stream', 'withdraw_method') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
