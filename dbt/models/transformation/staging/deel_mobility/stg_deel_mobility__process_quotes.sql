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
        processed_at,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility', 'process_quotes') }}
    where
        _fivetran_deleted = false
)

select *
from final
