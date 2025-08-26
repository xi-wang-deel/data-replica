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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        flow_published_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_onboarding_stream', 'active_products') }}
    where
        "_meta/op" != 'd'
        and
        deleted_at is null
)

select *
from final
