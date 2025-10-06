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
        usd_amount::number as usd_amount,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility_stream', 'process_quote_items') }}
    where
        "_meta/op" != 'd'
)

select *
from final
