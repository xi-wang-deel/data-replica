-- fact_client_payment_statements.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'fintech',
    tags = ['hourly']
) }}

with final as (
    select
    -- Primary Key
        payment_statement_id,

        -- IDs
        team_id,
        organization_id,

        -- Strings
        payment_type,
        payment_currency,
        payment_method,
        reconciliation_status,
        status,

        -- Numerics
        actual_amount_paid,
        payment_processing_fee,
        allocated_amount,
        payment_amount_due,
        payment_amount,
        fee_credit_applied,
        amount,
        reconciled_amount,
        payment_balance_amount,
        deel_fee,
        exchange_fee,
        fx_exchange_fee_payment_currency,
        ps_payment_currency_rate,
        ps_fx_risks,
        ps_fx_risk,
        payment_conversion_rate,
        payment_amount_usd,
        payment_amount_due_usd,
        reconciled_amount_usd,
        fx_exchange_fee_usd,
        payment_adjustment_amount,
        payment_adjustment_amount_usd,

        -- Booleans
        is_org_to_be_allocated_since_2024,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        due_date,
        updated_at,
        cancelled_at,
        money_received_at,
        processing_at,
        created_at,
        payment_approved_at,
        paid_at

        -- Semi-structured data

        -- Other
    from {{ ref('int_client_payment_statements') }}
)

select *
from final
