-- stg_deel_it_public__invoices

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        reference_id,
        hofy_subsidiary_id,
        organization_id,
        billing_entity_id,
        invoice_time,
        payment_terms,
        due_date,
        status,
        draft_at,
        open_at,
        processing_payment_at,
        paid_at,
        overdue_at,
        voided_at,
        is_credit_note,
        total_price_amount,
        total_price_currency,
        amount_paid,
        two_amount_paid,
        two_id,
        two_payment_reference,
        two_invoice_type,
        two_recourse_amount,
        two_non_recourse_amount,
        deel_id as deel_invoice_id,
        invoicing_subsidiary_currency,
        invoicing_subsidiary_exchange_rate,
        invoicing_subsidiary_id
    from {{ source('deelit_public_stream', 'invoices') }}
    --Remove deleted rows
    where "_meta/op" != 'd'
)

select *
from final
