-- reconciliation_revenue_contractor_withdrawals

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        unique_key,
        tms_reconciliation_id,
        ns_reconciliation_id,
        withdrawal_id,
        journal_entry_id,

        -- Strings
        deel_platform_type,
        source,
        match_case_description,

        -- Numerics
        fintech_revenue_lc,
        fintech_revenue_usd,
        ns_amount_lc,
        ns_amount_usd,
        diff_lc,
        diff_usd,
        fintech_revenue_reconciliation_usd,
        -- Booleans
        is_amount_consistent,
        is_date_match,
        -- Dates
        ns_transaction_date,
        -- Timestamps
        tms_transaction_created_at,
        withdrawal_created_at

    from {{ ref('int_netsuite_reconciliation_revenue_contractor_withdrawals') }}
)

select *
from final
