-- stg_deel_mobility__process_quote_items.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = '',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as quote_item_id,
        quote_id,
        quote_item_type_id,

        -- Strings
        currency,

        -- Numerics
        amount,
        usd_amount,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility', 'process_quote_items') }}
    where
        _fivetran_deleted = false
)

select *
from final
