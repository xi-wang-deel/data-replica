-- stg_deel_public__invoice_payments_transactions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['invoice_id', 'payments_transaction_id','amount']) }} as unique_key,
        invoice_id,
        payments_transaction_id,

        -- Strings

        -- Numerics
        amount,
        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        null as deleted_at,
        _fivetran_synced

        -- Semi-structured data
    from {{ source('deel_public', 'invoice_payments_transactions') }}
    where _fivetran_deleted = false
    -- duplicate rows with the same invoice_id, payments_transaction_id, and amount
    qualify row_number() over (partition by invoice_id, payments_transaction_id, amount order by _fivetran_synced desc) = 1
)

select *
from final
