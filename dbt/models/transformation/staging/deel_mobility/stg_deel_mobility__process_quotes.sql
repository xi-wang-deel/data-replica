-- stg_deel_mobility__process_quotes.sql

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
        id as quote_id,
        invoice_id,
        invoice_public_id,
        process_id,
        created_by,


        -- Strings
        description,

        -- Numerics
        monthly_fee,

        -- Booleans

        -- Dates

        -- Timestamps
        processed_at::timestamp_tz as processed_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility_stream', 'process_quotes') }}
    where
        "_meta/op" != 'd'
)

select *
from final
