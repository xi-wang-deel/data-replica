-- treasury_cash_classified

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        unique_key,
        financial_transaction_id,
        reconciliation_id,
        financial_account_id,
        -- Strings
        direction,
        invoice_payment_method,
        deel_platform_type,
        currency,
        provider,
        invoice_type,
        full_cash_category,
        cash_category_l1,
        cash_category_l2,
        cash_category_l3,
        cash_category_method,
        contract_type,
        fx_forecast_allocation,
        -- Numerics
        amount_usd,
        -- Booleans
        -- Dates
        -- Timestamps
        created_at
        -- Semi-structured data

    from {{ ref('int_treasury_cash_classified') }}
)

select * from final
