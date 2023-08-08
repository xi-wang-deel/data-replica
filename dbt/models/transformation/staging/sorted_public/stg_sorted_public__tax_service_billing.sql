-- stg_sorted_public__tax_service_billing.sql

{{
  config(
    materialized = 'view',
    schema = 'sorted_public',
    tags = ['sorted', 'hourly']
  )
}}

with final as (
    select

        -- IDs
        tsb.id as tax_service_billing_id,
        tsb.business_id,
        tsb.tax_advisory_id,
        tsb.tax_advisor_id,
        tsb.payment_intent_id,
        tsb.ticket_id,

        -- Strings
        tsb.platform_fee_total_currency,
        tsb.platform_fee_net_currency,
        tsb.service_type,
        tsb.state,
        tsb.total_net_amount_currency,
        tsb.invoice_number,
        tsb.custom_description,
        tsb.reason,
        tsb.billing_country_code,

        -- Numerics
        tsb.platform_fee_total,
        tsb.platform_fee_net,
        tsb.total_net_amount,

        -- Booleans
        tsb.has_failed_attempt,
        tsb.has_invoice_error,
        tsb.has_notification_error,

        -- Dates
        tsb.service_date,
        tsb.payment_date,
        tsb.price_set_on_date,

        -- Timestamps
        tsb.created_at,
        tsb.updated_at

        -- Semi-structured data

    from {{ source('sorted_public', 'taxservicebilling') }} as tsb
)

select *
from final
