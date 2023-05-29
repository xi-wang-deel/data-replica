{{
  config(
    materialized = 'table',
    database = env_var ('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'business_control',
    tags = ['hourly', 'business_control'],
) }}

with final as (
    select
        analysed_month,
        revenue_stream,
        parent_invoice_id,
        currency,
        payment_currency,
        parent_fx_rate,
        parent_calculated_rate,
        parent_amount_in_local_currency,
        parent_amount_usd,
        child_exchange_fee_usd,
        parent_exchange_fee_usd,
        revenue_in_usd,
        impact,
        impact_flags
    from {{ ref('fact_fintech_invoice_checks') }}
)

    select * from final
