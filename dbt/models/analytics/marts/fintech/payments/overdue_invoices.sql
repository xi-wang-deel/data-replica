-- overdue_invoices

{{
  config(
    materialized = 'view',
    unique_key = 'primary_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        primary_key,
        invoice_id,
        organization_id,
        recipient_legal_entity_id,
        shield_agreement_datum_id,
        contract_id,

        -- Strings
        currency,
        invoice_type,
        contract_type,
        contract_type_main,
        product_category,
        invoice_category,
        status,
        payment_method_type,
        admin_dash_link,

        -- Numerics
        amount_lc,
        amount_usd,
        days_overdue,
        net_x_days,

        -- Booleans
        is_overdue_now,
        is_written_off,
        is_latest_invoice_state,

        -- Dates
        reporting_date,

        -- Timestamps
        updated_at,
        issued_at,
        due_date,
        money_received_at,
        payment_processed_at,
        paid_at
        -- Semi-structured data
    from {{ ref('int_cached_overdue_invoices') }}
)

select *
from final
