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
        integration_id,

        -- Strings
        payment_method,
        status,

        -- Numerics

        -- Booleans
        is_default,
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at,
        deleted_at,
        _fivetran_synced,

        -- Semi-structured data
        payload
    from {{ source('deel_public', 'withdraw_method') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
