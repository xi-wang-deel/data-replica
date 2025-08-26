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
        try_to_number(amount::varchar, 17, 2) as amount_lc,
        try_to_number(amount_exchanged::varchar, 17, 2) as amount_usd,
        days_overdue,
        net_x_days,

        -- Booleans
        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        issued_at::timestamp_tz as issued_at,
        due_date::timestamp_tz as due_date,
        _record_merged_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data
    from
        {{ source('deel_credit_control_stream', 'cached_overdue_invoices') }}
)

select *
from final
