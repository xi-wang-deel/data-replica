-- fact_advances.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly', 'fintech']
) }}


with final as (
    select
        -- IDs
        advance_id,
        root_advance_id,
        contract_id,
        contractor_id,
        automation_rule_id,

        -- Strings
        status,
        approval_required_reason,
        limit_version,
        tos_version,
        approval_type,
        advance_amount_bucket,
        origin,
        out_of_limit_bucket,
        created_date_category,
        custom_status,
        exchange_currency,

        -- Numerics
        advance_amount_lc,
        advance_amount_usd,
        discount_amount_usd,
        discount_rate,
        purchased_amount_usd,
        limit_amount,
        out_of_limit_pct,
        days_until_due,
        approved_advance_index,
        paid_advance_index,
        days_to_repay_against_due_date,
        days_to_repay_against_withdrawn_date,
        repayment_amount_usd,
        repayments_count,
        external_repayment_amount,
        external_repayments_count,
        internal_repayment_amount,
        internal_repayments_count,
        fx_revenue_usd,
        exchange_amount,
        exchange_rate,

        -- Booleans
        is_overdue_for_over_2_days,
        has_been_overdue,
        has_been_paid,
        is_paid_within_grace_period,
        is_within_grace_period,
        is_new_advance_user,
        is_new_paying_advance_user,
        is_first_advance_touch,
        is_repaid_with_failed_invoice,

        -- Dates
        settled_or_current_date,

        -- Timestamps
        created_at,
        pending_at,
        updated_at,
        agreed_at,
        approved_at,
        settled_at,
        declined_at,
        due_date,
        first_overdue_at,
        first_settled_at,
        withdrawn_at,

        -- Semi-structured data
        failed_transaction_ids,
        failed_invoice_ids
    from {{ ref('int_deel_advances') }}
)

select *
from final
