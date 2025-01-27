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
        exchanged_currency,
        payment_method_type as payment_method,
        payment_method_vendor_type as payment_method_vendor,
        -- Numerics
        payment_amount,
        exchanged_amount,
        payment_processing_fee,
        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data
            as metadata
    from {{ source('deel_client_payments', 'payment_statement_transactions') }}
    where _fivetran_deleted = false
)

select *
from final
