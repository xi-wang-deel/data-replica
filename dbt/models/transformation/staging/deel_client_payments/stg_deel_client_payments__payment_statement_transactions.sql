-- stg_deel_client_payments__payment_statement_transactions.sql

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
        id as payment_statement_transaction_id,
        payment_statement_id,
        payment_method_id,
        payment_method_vendor_id,
        -- Strings
        status,
        exchanged_currency,
        payment_method_type as payment_method,
        payment_method_vendor_type as payment_method_vendor,
        payment_provider_reference,
        -- Numerics
        try_to_number(payment_amount::varchar) as payment_amount,
        try_to_number(exchanged_amount::varchar) as exchanged_amount,
        try_to_number(payment_processing_fee::varchar) as payment_processing_fee,
        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        estimated_settlement_date::timestamp_tz as estimated_settlement_at,

        -- Semi-structured data
        parse_json(metadata::varchar) as metadata
    from {{ source('deel_client_payments_stream', 'payment_statement_transactions') }}
    where "_meta/op" != 'd'
)

select *
from final
