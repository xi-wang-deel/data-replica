-- reconciliation_contractor_payins

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        transaction_id,
        profile_id,
        invoice_id,
        tms_reconciliation_id,
        ns_journal_entry_id,
        ns_internal_org_id,
        ns_transaction_id,
        ns_transaction_line_id,
        ns_external_id,
        ns_list_transaction_id,
        ns_advance_id,
        ns_invoice_paid_to_contractor_id,

        -- Strings
        source,
        transaction_currency,
        ns_currency,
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
        is_tms_reconciled,
        is_amount_consistent,
        is_date_match,

        -- Dates
        ns_transaction_date,
        invoice_paid_date,
        paid_date,
        tms_transaction_date,

        -- Timestamps
        invoice_paid_at,
        paid_at

        -- Semi-structured data

    from {{ ref('int_netsuite_reconciliation_contractor_payins') }}
)

select *
from final
