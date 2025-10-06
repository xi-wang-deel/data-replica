-- int_platform_invoice_enriched_account_receivable

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'invoice_id',
    tags = ['hourly']
  )
}}

{% set list_months = generate_month_list_from_date() %} -- Returns list of dates formatted as - line[1]: 2024_01_01, line[2]: 2024-01-01

with load_credit_notes as (
    select
        refund_for,
        {% for line in list_months %}
            min(iff(issued_at::date >= '{{ line[2] }}' or issued_at is null, issued_at, null)) as credit_note_after_{{ line[1] }}_issued_at,
        {% endfor %}

    from {{ ref('int_credit_notes') }}
    where refund_for is not null
    group by all
),
load_child_invoices as (
    select
        *
    from {{ ref('int_child_invoices') }}
),
load_legal_entity as (
    select
        *
    from {{ ref('int_legal_entity') }}
),
load_contracts as (
    select
        *
    from {{ ref('int_contracts') }}
),
load_fintech_parent_invoice as (
    select
        *
    from {{ ref('int_fintech_parent_invoices') }}
),
fintech_parent_invoices_dedup as (
    select
        invoice_id,
        client_payment_invoice_type,
        boolor_agg(is_payment_with_client_balance) as is_payment_with_client_balance,
        min(transaction_created_at) as transaction_created_at,
        min(deel_organization_type) as deel_organization_type,
        min(status) as status,
        min(fintech_invoice_payment_status) as fintech_invoice_payment_status,
        min(paid_at) as paid_at,
        min(due_date) as due_date

    from load_fintech_parent_invoice
    group by all
),
load_fintech_child_invoice as (
    select
        *
    from {{ ref('int_fintech_child_invoices') }}
),
load_organization as (
    select
        *
    from {{ ref('base_organization') }}
),
child_invoices_enriched as (
    select
        child_invoices.*,
        credit_notes.*,
        contracts.contract_owning_legal_entity_country,
        contracts.name as contract_name,
        sender.legal_entity_name as sender_legal_entity_name,
        sender.organization_id as sender_organization_id,
        recipient.legal_entity_name as recipient_legal_entity_name,
        organization.name as organization_name,
        organization.legal_company_name_clean

    from load_child_invoices as child_invoices
        left join load_contracts as contracts
            on contracts.contract_id=child_invoices.contract_id
        left join load_credit_notes as credit_notes
            on credit_notes.refund_for=child_invoices.invoice_id
        left join load_legal_entity as sender
            on sender.legal_entity_id=child_invoices.sender_legal_entity_id
        left join load_legal_entity as recipient
            on recipient.legal_entity_id=child_invoices.recipient_legal_entity_id
        left join load_organization as organization
            on organization.organization_id=child_invoices.organization_id
),
invoice_by_shield_child_invoice_id as (
    select
        distinct
        shield_child_invoice_id
    from load_fintech_child_invoice
    where shield_child_invoice_id is not null
),
child_invoices_joined as (
     select
         distinct
         child_invoices.invoice_id,
         child_invoices.contract_id,
         child_invoices.status,
         child_invoices.currency,
         child_invoices.type as invoice_type,
         child_invoices.payment_method,
         child_invoices.issued_at,
         child_invoices.paid_at,
         child_invoices.due_date,
         child_invoices.is_written_off,
         child_invoices.contract_owning_legal_entity_country,
         child_invoices.contract_name,
         child_invoices.organization_name,
         child_invoices.organization_id as organization_id,
         child_invoices.legal_company_name_clean,
         child_invoices.sender_legal_entity_id,
         child_invoices.sender_legal_entity_name,
         child_invoices.sender_organization_id,
         child_invoices.recipient_legal_entity_id,
         child_invoices.recipient_legal_entity_name,
         {% for line in list_months %}
            child_invoices.credit_note_after_{{ line[1] }}_issued_at,
         {% endfor %}
         child_invoices.updated_at,
         child_invoices.contract_type,
         child_invoices.contract_type_main,
         child_invoices.amount_usd * -1 as platform_amount_usd,
         child_invoices.amount * -1 as platform_amount_lc,

         -- Shield invoice
         iff(shield_invoice.shield_child_invoice_id is not null, true, false) as is_shield_invoice,
         child_fin.shield_child_invoice_id,

         -- Joined using parent_invoice_id
         parent_fin.transaction_created_at as parent_transaction_created_at,
         parent_fin.deel_organization_type as parent_deel_organization_type,
         parent_fin.status as parent_status,
         parent_fin.fintech_invoice_payment_status as parent_fintech_invoice_payment_status,
         parent_fin.client_payment_invoice_type as parent_fintech_client_payment_invoice_type,
         parent_fin.is_payment_with_client_balance as parent_fintech_is_payment_with_client_balance,
         parent_fin.paid_at as parent_paid_at,
         parent_fin.due_date as parent_due_date,

         -- Joined using adjusted_parent_invoice_id
         parent_fin_adjusted.transaction_created_at as adjusted_parent_transaction_created_at,
         parent_fin_adjusted.deel_organization_type as adjusted_parent_deel_organization_type,
         parent_fin_adjusted.status as adjusted_parent_status,
         parent_fin_adjusted.fintech_invoice_payment_status as adjusted_parent_fintech_invoice_payment_status,
         parent_fin_adjusted.client_payment_invoice_type as adjusted_parent_fintech_client_payment_invoice_type,
         parent_fin_adjusted.is_payment_with_client_balance as adjusted_parent_fintech_is_payment_with_client_balance,
         parent_fin_adjusted.paid_at as adjusted_parent_paid_at


     from child_invoices_enriched as child_invoices
        -- Parent table using parent_invoice_id
        left join fintech_parent_invoices_dedup as parent_fin
            on parent_fin.invoice_id=child_invoices.parent_invoice_id
        -- Parent table using adjusted_parent_invoice_id
        left join load_fintech_child_invoice as child_fin
            on child_fin.invoice_id=child_invoices.invoice_id
        left join fintech_parent_invoices_dedup as parent_fin_adjusted
            on parent_fin_adjusted.invoice_id=child_fin.adjusted_parent_invoice_id
        -- Join with child using shield_child_invoice_id
        left join invoice_by_shield_child_invoice_id as shield_invoice
            on shield_invoice.shield_child_invoice_id=child_invoices.invoice_id
),
final as (
    select
        -- IDs
        invoice_id,
        contract_id,
        organization_id,
        sender_legal_entity_id,
        sender_organization_id,
        recipient_legal_entity_id,
        shield_child_invoice_id,

        -- Strings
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

        -- Booleans
        is_written_off,
        is_shield_invoice,
        parent_fintech_is_payment_with_client_balance,
        adjusted_parent_fintech_is_payment_with_client_balance,

        -- Dates
        due_date,
        parent_due_date,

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

    from child_invoices_joined
)
select
    *
from final