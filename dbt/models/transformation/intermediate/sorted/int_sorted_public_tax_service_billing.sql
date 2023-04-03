{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sorted_public',
    tags = ['sorted','daily']
  )
}}


with conversion as (

    select

        conversion_date,
        from_currency,
        to_currency,
        fx_rate

    from {{ ref('int_forex') }}
),

final as (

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
        tsb.total_net_amount_currency,
        tsb.service_type,
        tsb.state,
        tsb.invoice_number,
        tsb.custom_description,
        tsb.reason,
        tsb.billing_country_code,

        -- Numerics
        tsb.platform_fee_total,
        iff(tsb.platform_fee_total_currency = 'USD', 1, c.fx_rate)::numeric(38, 8) as conversion_rate_platform_fee_total,
        round(tsb.platform_fee_total / conversion_rate_platform_fee_total, 2) as platform_fee_total_usd,
        tsb.platform_fee_net,
        iff(tsb.platform_fee_net_currency = 'USD', 1, c1.fx_rate)::numeric(38, 8) as conversion_rate_platform_fee_net,
        round(tsb.platform_fee_net / conversion_rate_platform_fee_net, 2) as platform_fee_net_usd,
        tsb.total_net_amount,
        iff(tsb.total_net_amount_currency = 'USD', 1, c2.fx_rate)::numeric(38, 8) as conversion_rate_total_net_amount,
        round(tsb.total_net_amount / conversion_rate_total_net_amount, 2) as total_net_amount_usd,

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

    from {{ ref('stg_sorted_public__tax_service_billing') }} as tsb

        left join conversion as c
            on tsb.platform_fee_total_currency = c.to_currency
            and coalesce(tsb.payment_date, tsb.created_at)::date = c.conversion_date

        left join conversion as c1
            on tsb.platform_fee_net_currency = c1.to_currency
            and coalesce(tsb.payment_date, tsb.created_at)::date = c1.conversion_date

        left join conversion as c2
            on tsb.total_net_amount_currency = c2.to_currency
            and coalesce(tsb.payment_date, tsb.created_at)::date = c2.conversion_date
)

select *
from final