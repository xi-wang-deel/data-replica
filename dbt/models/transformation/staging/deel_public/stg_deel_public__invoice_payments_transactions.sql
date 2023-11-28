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
        {{ dbt_utils.generate_surrogate_key(['invoice_id', 'payments_transaction_id']) }} as unique_key,
        invoice_id,
        payments_transaction_id,
        null as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'invoice_payments_transactions') }}
    where _fivetran_deleted = false
)

select *
from final
