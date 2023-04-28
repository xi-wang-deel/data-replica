{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sorted_public',
    tags = ['sorted','hourly']
  )
}}


select

    -- IDs
    tsb.tax_service_billing_id,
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
    tsb.conversion_rate_platform_fee_total,
    tsb.platform_fee_total_usd,
    tsb.platform_fee_net,
    tsb.conversion_rate_platform_fee_net,
    tsb.platform_fee_net_usd,
    tsb.total_net_amount,
    tsb.conversion_rate_total_net_amount,
    tsb.total_net_amount_usd,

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

from {{ ref('int_sorted_public_tax_service_billing') }} as tsb
