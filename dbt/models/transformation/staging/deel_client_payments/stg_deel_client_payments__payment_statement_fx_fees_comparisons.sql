-- stg_deel_client_payments__payment_statement_fx_fees_comparisons.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_client_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as comparison_id,
        payment_statement_id as invoice_id,

        -- Strings
        fx_config_key,

        -- Numerics
        try_to_number(standard_exchange_fee::varchar) as standard_exchange_fee,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(fx_fees_standard::varchar) as fx_fees_standard

    from {{ source('deel_client_payments_stream', 'payment_statement_fx_fees_comparisons') }}
    where "_meta/op" != 'd'
)

select *
from final
