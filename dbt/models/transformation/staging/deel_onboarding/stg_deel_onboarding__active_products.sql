-- stg_deel_onboarding__active_products.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_onboarding',
    unique_key = 'active_product_id',
    tags = ['hourly', 'onboarding']
  )
}}

with final as (
    select
        -- IDs
        id as active_product_id,
        entity_id,
        product_id,

        -- Strings

        -- Numerics

        -- Booleans
        call_scheduled as is_call_scheduled,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_onboarding', 'active_products') }}
    where
        _fivetran_deleted = false
        and
        deleted_at is null
)

select *
from final
