--fact_fintech_invoice_monthly_checks.sql
{{
  config(
    materialized = 'view',
    database = env_var ('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'business_control',
    tags = ['daily', 'business_control'],
) }}

with final as (
    select
        unique_key,
        analysed_month,
        parent_invoice_id,
        currency,
        payment_currency,
        parent_fx_rate,
        parent_calculated_rate,
        parent_amount_in_local_currency,
        parent_amount_usd,
        provider_fixed_usd,
        provider_variable_usd,
        child_exchange_fee_usd,
        parent_exchange_fee_usd,
        payinspread_revenue_in_usd,
        providerfixed_revenue_in_usd,
        providervariable_revenue_in_usd,
        payinspread_impact,
        providerfixed_impact,
        providervariable_impact,
        payinspread_flag,
        providerfixed_flag,
        providervariable_flag
    from {{ ref('int_fintech_invoice_checks') }}
)

select * from final
