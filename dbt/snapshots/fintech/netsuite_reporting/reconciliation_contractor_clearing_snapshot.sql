-- reconciliation_contractor_clearing_snapshot.sql

{% snapshot reconciliation_contractor_clearing_snapshot %} -- noqa

{{ config(
    target_schema = 'fintech',
    strategy = 'check',
    unique_key = 'unique_key',
    check_cols = 'all',
    tags = ['netsuite_accounts']
  )
}}

    select
        -- IDs
        unique_key,

        -- IDs
        platform_invoice_id,
        ns_journal_entry_id,

        -- Strings
        match_case_description,
        source,
        transaction_type,
        ns_invoice_id,
        ns_transaction_id::text as ns_transaction_id,
        ns_link_to_inv_invoice_id,
        ns_external_id,
        ns_external_id_prefix,
        ns_external_id_suffix,
        null as ns_memo,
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
        platform_at,

        -- Semi-structured data
        ns_journal_entry_id_array,
        ns_posting_date_array
    from {{ ref('int_netsuite_reconciliation_contractor_clearing') }}

{% endsnapshot %}
