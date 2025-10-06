-- stg_deel_it_public__invoice_entries

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        cast(id as string) as id,
        invoice_id,
        order_id,
        description,
        rental_contract_id,
        purchase_contract_id,
        contract_addon_id,
        cast(type as string) as invoice_entry_type,
        invoice_time,
        organization_id,
        quantity,
        price_amount,
        cast(price_currency as string) as price_currency,
        cast(billing_entity_id as string) as billing_entity_id,
        hofy_subsidiary_id,
        created_at,
        deleted_at,
        is_invoiced,
        tax_code,
        tax_vat_code,
        tax_rate,
        tax_amount,
        is_quote,
        repayment_plan_id,
        invoicing_subsidiary_id,
        revenue_recognition_start_on,
        revenue_recognition_end_on
    from {{ source('deelit_public_stream', 'invoice_entries') }}
    --Remove deleted rows
    where "_meta/op" != 'd'
)

select *
from final
