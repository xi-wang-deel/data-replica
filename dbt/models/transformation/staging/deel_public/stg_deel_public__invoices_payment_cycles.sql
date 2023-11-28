-- stg_deel_public__invoices_payment_cycles.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['invoiceid' , 'paymentcycleid']) }} as unique_key,
        invoiceid as invoice_id,
        paymentcycleid as payment_cycle_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'invoicepaymentcycles') }}
    where _fivetran_deleted = false
)

select *
from final
