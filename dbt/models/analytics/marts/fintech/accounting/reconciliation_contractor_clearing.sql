-- reconciliation_contractor_clearing

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

with final as (
    select
        -- Primary Key
        unique_key,

        -- IDs
        platform_invoice_id,
        ns_journal_entry_id,

        -- Strings
        match_case_description,
        source,
        ns_invoice_id,
        ns_transaction_id,
        ns_link_to_inv_invoice_id,
        ns_external_id,
        ns_external_id_prefix,
        ns_external_id_suffix,
        ns_memo,
        ns_created_by_email,

        -- Numerics
        platform_amount_usd,
        platform_amount_lc,
        ns_amount_usd,
        ns_amount_lc,
        diff_usd,
        abs_diff_usd,

        -- Booleans
        is_amount_consistent,
        ns_is_ns_automated_creation,

        -- Dates
        ns_transaction_date,
        ns_posting_date,

        -- Timestamps
        platform_at

        -- Semi-structured data

    from {{ ref('int_netsuite_reconciliation_contractor_clearing') }}
)

select *
from final
