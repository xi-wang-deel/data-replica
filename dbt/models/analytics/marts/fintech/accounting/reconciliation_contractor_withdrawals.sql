-- reconciliation_contractor_withdrawals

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
        transaction_id,
        profile_id,
        tms_reconciliation_id,
        journal_entry_id,
        internal_org_id,

        -- Strings
        transaction_currency,
        match_case_description,

        -- Numerics
        amount_lc,
        amount_usd,
        ns_amount_lc,
        ns_amount_usd,
        diff_lc,
        diff_usd,
        -- Booleans
        has_same_profile_id,
        is_amount_consistent,
        is_tms_reconciled,
        is_date_match,
        -- Dates
        paid_date,
        ns_transaction_date,
        tms_transaction_date
        -- Timestamps
        -- Semi-structured data

    from {{ ref('int_netsuite_reconciliation_contractor_withdrawals') }}
)

select *
from final
