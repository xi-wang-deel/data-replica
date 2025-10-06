-- fintech_deel_advances.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        advance_id,
        root_advance_id,
        contract_id,
        contractor_id,
        -- Strings
        status,
        approval_type,
        custom_status,
        advance_currency,
        -- Numerics
        advance_amount_lc,
        advance_amount_usd,
        discount_amount_usd,
        discount_rate,
        purchased_amount_usd,
        repayment_amount_usd,
        repayments_count,
        external_repayment_amount,
        external_repayments_count,
        internal_repayment_amount,
        internal_repayments_count,
        fx_revenue_usd,
        total_revenue_usd,
        days_until_due,
        -- Booleans
        has_been_overdue,
        has_been_paid,
        -- Dates
        settled_or_current_date,
        -- Timestamps
        created_at,
        approved_at,
        updated_at,
        settled_at,
        due_date,
        withdrawn_at
        -- Semi-structured data
    from {{ ref('int_fintech_deel_advances') }}
)

select *
from final
