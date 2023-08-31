-- refunded_invoices.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with final as (
    select
       child.root_invoice_id,
       child.invoice_id as child_invoice_id,
       child.status as child_invoice_status,
       child.exchange_fees[child.payment_currency]::numeric(38, 8) as child_invoice_exchange_fees,
       credit_note.invoice_id as refunded_invoice_id,
       credit_note.refund_for,
       credit_note.status as refunded_invoice_status,
       credit_note.type,
       credit_note.amount
    from
        {{ ref('stg_deel_public__invoice') }} child
        join {{ ref('stg_deel_public__invoice') }} credit_note on credit_note.refund_for = child.invoice_id
    where
        child.status = 'refunded'
        and credit_note.status = 'paid'
)

select *
from final
