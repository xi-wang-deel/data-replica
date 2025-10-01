-- netsuite_transaction_lines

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
        account_number,
        reconciliation_id,
        invoice_id,
        journal_entry_id,
        transaction_id,
        manual_transaction_pair_id,
        transaction_line_invoice_id,
        profile_id,
        organization_id,
        internal_org_id,
        transaction_entity_id,
        reversal_transaction_id,
        entity_id,
        -- Strings
        account_description,
        account_name,
        account_type,
        account_category,
        currency,
        subsidiary_currency,
        transaction_line_memo,
        created_by_email,
        account_subsidiary_name,
        account_subsidiary_full_name,
        transaction_subsidiary_name,
        transaction_subsidiary_full_name,
        transaction_entity_name,
        vendor_entity_name,
        approval_status_name,
        -- Numerics
        lc_amount,
        usd_amount,
        subsidiary_currency_amount,
        fx_rate,
        lc_fx_rate,
        subsidiary_currency_fx_rate,

        external_id,
        external_id_prefix,
        external_id_suffix,
        link_to_inv,
        -- Booleans
        is_ns_automated_creation,
        is_manual_transaction_matching,

        -- Dates
        transaction_date,
        posting_date,
        reversal_date,

        -- Timestamps
        transaction_created_at

        -- Semi-structured data

    from {{ ref('int_netsuite_transaction_lines') }}
)

select *
from final
