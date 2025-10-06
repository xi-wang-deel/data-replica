-- int_netsuite_reconciliation_account_receivable

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

{% set list_months = generate_month_list_from_date() %} -- Returns list of dates formatted as - line[1]: 2024_01_01, line[2]: 2024-01-01

with platform as (
    select
        *
    from {{ ref('int_platform_invoice_enriched_account_receivable') }}
),
netsuite as (
    {{ dbt_utils.union_relations([
        ref('int_netsuite_by_invoice_account_receivable'),
        ref('int_netsuite_by_fx_reevaluation_account_receivable')
    ]) }}
),
joined_data as (
    select
        case
            when p.invoice_id is not null and ns.netsuite_invoice_id is not null then 'platform_and_ns'
            when p.invoice_id is null and ns.netsuite_invoice_id is not null then 'ns_only'
            when p.invoice_id is not null and ns.netsuite_invoice_id is null then 'platform_only'
            when p.invoice_id is null and ns.netsuite_invoice_id is null then 'both_null'
        end as invoice_id_source,
        p.*,
        ns.*

    from platform as p
    full outer join netsuite as ns on try_to_number(ns.netsuite_invoice_id)=p.invoice_id
),
final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['invoice_id', 'netsuite_invoice_id', 'netsuite_fx_reevaluation_unique_id']) }} as unique_key,
        invoice_id,
        netsuite_invoice_id,
        netsuite_fx_reevaluation_unique_id,
        contract_id,
        organization_id,
        sender_legal_entity_id,
        sender_organization_id,
        recipient_legal_entity_id,
        shield_child_invoice_id,

        -- Strings
        invoice_id_source,
        netsuite_invoice_type,
        netsuite_array_journal_entry_id,
        status,
        currency,
        invoice_type,
        payment_method,
        contract_type,
        contract_type_main,
        contract_owning_legal_entity_country,
        contract_name,
        organization_name,
        legal_company_name_clean,
        sender_legal_entity_name,
        recipient_legal_entity_name,
        parent_deel_organization_type,
        parent_status,
        parent_fintech_invoice_payment_status,
        parent_fintech_client_payment_invoice_type,
        adjusted_parent_deel_organization_type,
        adjusted_parent_status,
        adjusted_parent_fintech_invoice_payment_status,
        adjusted_parent_fintech_client_payment_invoice_type,

        -- Numerics
        platform_amount_usd,
        platform_amount_lc,
        netsuite_fx_reevaluation_usd_amount,
        has_netsuite_transaction_before_2023_01_01,
        netsuite_amount_2023_01_01_usd,
        netsuite_amount_2023_01_01_lc,
        has_netsuite_transaction_before_2023_02_01,
        netsuite_amount_2023_02_01_usd,
        netsuite_amount_2023_02_01_lc,
        has_netsuite_transaction_before_2023_03_01,
        netsuite_amount_2023_03_01_usd,
        netsuite_amount_2023_03_01_lc,
        has_netsuite_transaction_before_2023_04_01,
        netsuite_amount_2023_04_01_usd,
        netsuite_amount_2023_04_01_lc,
        has_netsuite_transaction_before_2023_05_01,
        netsuite_amount_2023_05_01_usd,
        netsuite_amount_2023_05_01_lc,
        has_netsuite_transaction_before_2023_06_01,
        netsuite_amount_2023_06_01_usd,
        netsuite_amount_2023_06_01_lc,
        has_netsuite_transaction_before_2023_07_01,
        netsuite_amount_2023_07_01_usd,
        netsuite_amount_2023_07_01_lc,
        has_netsuite_transaction_before_2023_08_01,
        netsuite_amount_2023_08_01_usd,
        netsuite_amount_2023_08_01_lc,
        has_netsuite_transaction_before_2023_09_01,
        netsuite_amount_2023_09_01_usd,
        netsuite_amount_2023_09_01_lc,
        has_netsuite_transaction_before_2023_10_01,
        netsuite_amount_2023_10_01_usd,
        netsuite_amount_2023_10_01_lc,
        has_netsuite_transaction_before_2023_11_01,
        netsuite_amount_2023_11_01_usd,
        netsuite_amount_2023_11_01_lc,
        has_netsuite_transaction_before_2023_12_01,
        netsuite_amount_2023_12_01_usd,
        netsuite_amount_2023_12_01_lc,
        has_netsuite_transaction_before_2024_01_01,
        netsuite_amount_2024_01_01_usd,
        netsuite_amount_2024_01_01_lc,
        has_netsuite_transaction_before_2024_02_01,
        netsuite_amount_2024_02_01_usd,
        netsuite_amount_2024_02_01_lc,
        has_netsuite_transaction_before_2024_03_01,
        netsuite_amount_2024_03_01_usd,
        netsuite_amount_2024_03_01_lc,
        has_netsuite_transaction_before_2024_04_01,
        netsuite_amount_2024_04_01_usd,
        netsuite_amount_2024_04_01_lc,
        has_netsuite_transaction_before_2024_05_01,
        netsuite_amount_2024_05_01_usd,
        netsuite_amount_2024_05_01_lc,
        has_netsuite_transaction_before_2024_06_01,
        netsuite_amount_2024_06_01_usd,
        netsuite_amount_2024_06_01_lc,
        has_netsuite_transaction_before_2024_07_01,
        netsuite_amount_2024_07_01_usd,
        netsuite_amount_2024_07_01_lc,
        has_netsuite_transaction_before_2024_08_01,
        netsuite_amount_2024_08_01_usd,
        netsuite_amount_2024_08_01_lc,
        has_netsuite_transaction_before_2024_09_01,
        netsuite_amount_2024_09_01_usd,
        netsuite_amount_2024_09_01_lc,
        has_netsuite_transaction_before_2024_10_01,
        netsuite_amount_2024_10_01_usd,
        netsuite_amount_2024_10_01_lc,
        has_netsuite_transaction_before_2024_11_01,
        netsuite_amount_2024_11_01_usd,
        netsuite_amount_2024_11_01_lc,
        has_netsuite_transaction_before_2024_12_01,
        netsuite_amount_2024_12_01_usd,
        netsuite_amount_2024_12_01_lc,
        has_netsuite_transaction_before_2025_01_01,
        netsuite_amount_2025_01_01_usd,
        netsuite_amount_2025_01_01_lc,
        has_netsuite_transaction_before_2025_02_01,
        netsuite_amount_2025_02_01_usd,
        netsuite_amount_2025_02_01_lc,
        has_netsuite_transaction_before_2025_03_01,
        netsuite_amount_2025_03_01_usd,
        netsuite_amount_2025_03_01_lc,
        has_netsuite_transaction_before_2025_04_01,
        netsuite_amount_2025_04_01_usd,
        netsuite_amount_2025_04_01_lc,
        has_netsuite_transaction_before_2025_05_01,
        netsuite_amount_2025_05_01_usd,
        netsuite_amount_2025_05_01_lc,
        has_netsuite_transaction_before_2025_06_01,
        netsuite_amount_2025_06_01_usd,
        netsuite_amount_2025_06_01_lc,
        has_netsuite_transaction_before_2025_07_01,
        netsuite_amount_2025_07_01_usd,
        netsuite_amount_2025_07_01_lc,
        has_netsuite_transaction_before_2025_08_01,
        netsuite_amount_2025_08_01_usd,
        netsuite_amount_2025_08_01_lc,
        has_netsuite_transaction_before_2025_09_01,
        netsuite_amount_2025_09_01_usd,
        netsuite_amount_2025_09_01_lc,
        has_netsuite_transaction_before_2025_10_01,
        netsuite_amount_2025_10_01_usd,
        netsuite_amount_2025_10_01_lc,

        -- Booleans
        is_written_off,
        is_shield_invoice,
        parent_fintech_is_payment_with_client_balance,
        adjusted_parent_fintech_is_payment_with_client_balance,

        -- Dates
        due_date,
        parent_due_date,
        netsuite_fx_reevaluation_transaction_date,
        netsuite_fx_reevaluation_posting_date,
        netsuite_fx_reevaluation_reversal_date,

        -- Timestamps
        issued_at,
        paid_at,
        updated_at,
        parent_transaction_created_at,
        parent_paid_at,
        adjusted_parent_transaction_created_at,
        adjusted_parent_paid_at,
        credit_note_after_2023_01_01_issued_at,
        credit_note_after_2023_02_01_issued_at,
        credit_note_after_2023_03_01_issued_at,
        credit_note_after_2023_04_01_issued_at,
        credit_note_after_2023_05_01_issued_at,
        credit_note_after_2023_06_01_issued_at,
        credit_note_after_2023_07_01_issued_at,
        credit_note_after_2023_08_01_issued_at,
        credit_note_after_2023_09_01_issued_at,
        credit_note_after_2023_10_01_issued_at,
        credit_note_after_2023_11_01_issued_at,
        credit_note_after_2023_12_01_issued_at,
        credit_note_after_2024_01_01_issued_at,
        credit_note_after_2024_02_01_issued_at,
        credit_note_after_2024_03_01_issued_at,
        credit_note_after_2024_04_01_issued_at,
        credit_note_after_2024_05_01_issued_at,
        credit_note_after_2024_06_01_issued_at,
        credit_note_after_2024_07_01_issued_at,
        credit_note_after_2024_08_01_issued_at,
        credit_note_after_2024_09_01_issued_at,
        credit_note_after_2024_10_01_issued_at,
        credit_note_after_2024_11_01_issued_at,
        credit_note_after_2024_12_01_issued_at,
        credit_note_after_2025_01_01_issued_at,
        credit_note_after_2025_02_01_issued_at,
        credit_note_after_2025_03_01_issued_at,
        credit_note_after_2025_04_01_issued_at,
        credit_note_after_2025_05_01_issued_at,
        credit_note_after_2025_06_01_issued_at,
        credit_note_after_2025_07_01_issued_at,
        credit_note_after_2025_08_01_issued_at,
        credit_note_after_2025_09_01_issued_at,
        credit_note_after_2025_10_01_issued_at

        -- Semi-structured data

    from joined_data
)

select *
from final