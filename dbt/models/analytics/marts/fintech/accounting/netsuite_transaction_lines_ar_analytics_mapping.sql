-- netsuite_transaction_lines_ar_analytics_mapping

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

with final as (
    select
        -- Unique Key
        unique_key,

        --IDs
        invoice_id,
        transaction_line_invoice_id,
        journal_entry_id,
        transaction_id,
        reconciliation_id,
        manual_transaction_pair_id,
        external_id,
        deel_platform_id,
        sender_id,
        receiver_id,
        original_credited_invoice_id,
        organization_id,

        --Strings
        analytics_ns_mapping,
        transaction_line_memo,
        created_by_email,
        transaction_subsidiary_name,
        tms_platform_type,
        tms_explanation,
        organization_name,
        credit_note_status,
        credit_note_type,


        --Numerics
        amount_lc,
        amount_usd,

        --Booleans
        is_manual_transaction_matching,

        --Dates
        posting_date,
        transaction_created_at,
        reversal_date

    from {{ ref('int_netsuite_transaction_lines_ar_analytics_mapping') }}
)

select *
from final
