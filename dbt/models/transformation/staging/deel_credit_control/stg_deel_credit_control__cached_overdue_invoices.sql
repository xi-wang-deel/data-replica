-- stg_deel_credit_control__cached_overdue_invoices

{{
  config(
    materialized = 'view',
    schema = 'deel_credit_control',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as cached_record_id,
        invoice_id,
        organization_id,
        recipient_legal_entity_id,
        shield_agreement_datum_id,

        -- Strings
        currency,
        invoice_type,
        contract_type,
        product_category,
        invoice_category,

        -- Numerics
        amount as amount_lc,
        amount_exchanged as amount_usd,
        days_overdue,
        net_x_days,

        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        issued_at,
        due_date,
        _fivetran_synced
        -- Semi-structured data
    from
        {{ source('deel_credit_control', 'cached_overdue_invoices') }}
)

select *
from final
