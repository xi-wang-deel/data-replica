-- reconciliation_open_invoices

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    enabled = false,
    unique_key = 'unique_key',
    tags = ['hourly']
) }}


with load_child_invoices as (
    select
        invoice_id,
        contract_id,
        organization_id,
        type as invoice_type,
        payment_method,
        status as invoice_status,
        currency,
        amount_usd,
        amount,
        paid_at,
        issued_at,
        updated_at

    from {{ ref('int_child_invoices') }}
),

load_parent_invoices as (
    select
        invoice_id,
        status as parent_invoice_status,
        paid_at as parent_invoice_paid_at,
        deel_organization_type as parent_invoice_deel_organization_type,
        fintech_invoice_payment_status as parent_invoice_fintech_invoice_payment_status

    from {{ ref('fintech__margin_payin') }}
    where fintech_invoice_payment_status = 'unpaid'
),

load_fintech_child_invoices as (
    select
        invoice_id,
        adjusted_parent_invoice_id

    from {{ ref('fintech_child_invoices') }}
),

load_contracts as (
    select
        contract_id,
        contract_type_main

    from {{ ref('int_contracts') }}
),

load_credit_notes as (
    select
        invoice_id,
        refund_for,
        issued_at

    from {{ ref('int_credit_notes') }}
),

platform_child_invoices as (
    select
        ic.invoice_id as platform_invoice_id,
        ip.invoice_id as platform_parent_invoice_id,
        ic.contract_id as platform_contract_id,
        ic.organization_id as platform_organization_id,
        ic.issued_at as platform_invoice_issued_at,
        ic.paid_at as platform_invoice_paid_at,
        ic.updated_at as platform_invoice_updated_at,
        ic.invoice_type as platform_invoice_type,
        ic.payment_method as platform_payment_method,
        ic.amount as platform_amount,
        ic.amount_usd as platform_amount_usd,
        ic.currency as platform_currency,
        ic.invoice_status as platform_invoice_status,
        ip.parent_invoice_status as platform_parent_invoice_status,
        ip.parent_invoice_paid_at as platform_parent_invoice_paid_at,
        ip.parent_invoice_deel_organization_type as platform_parent_invoice_deel_organization_type,
        ip.parent_invoice_fintech_invoice_payment_status as platform_parent_invoice_fintech_invoice_payment_status,
        c.contract_type_main as platform_contract_type_main,
        cn.invoice_id as platform_credit_note_invoice_id,
        cn.refund_for as platform_refund_for,
        cn.issued_at as platform_credit_note_issued_at


    from load_child_invoices as ic
        left join load_fintech_child_invoices as fci
            on ic.invoice_id = fci.invoice_id
        left join load_parent_invoices as ip
            on fci.adjusted_parent_invoice_id = ip.invoice_id
        left join load_contracts as c
            on ic.contract_id = c.contract_id
        left join load_credit_notes as cn
            on ic.invoice_id = cn.refund_for
),

netsuite_ar as (
    select
        unique_key as transaction_line_id,
        invoice_id,
        journal_entry_id,
        external_id,
        currency,
        transaction_date,
        usd_amount,
        lc_amount

    from {{ ref('int_netsuite_transaction_lines') }}
    where
        account_number = '131001'
        and reversal_date is null
),

netsuite_ar_by_invoice as (
    select
        invoice_id as netsuite_invoice_id,
        array_agg(distinct journal_entry_id) as netsuite_list_journal_entry_id,
        array_agg(distinct external_id) as netsuite_list_external_id,
        array_agg(distinct currency) as netsuite_list_currency,
        min(transaction_date) as netsuite_first_transaction_date,
        max(transaction_date) as netsuite_last_transaction_date,
        sum(usd_amount) as netsuite_amount_usd,
        sum(lc_amount) as netsuite_amount,
        abs(netsuite_amount_usd) as netsuite_abs_amount_usd,
        abs(netsuite_amount) as netsuite_abs_amount

    from netsuite_ar
    group by all
),

platform_joined_netsuite as (
    select
        p.platform_invoice_id,
        ns.netsuite_invoice_id,
        p.platform_parent_invoice_id,
        p.platform_contract_id,
        p.platform_organization_id,
        p.platform_credit_note_invoice_id,
        p.platform_refund_for,
        case
            when p.platform_invoice_id is not null and ns.netsuite_invoice_id is not null then 'platform_and_netsuite'
            when p.platform_invoice_id is not null and ns.netsuite_invoice_id is null then 'platform_only'
        end as source,
        p.platform_invoice_type,
        p.platform_payment_method,
        p.platform_invoice_status,
        p.platform_parent_invoice_status,
        p.platform_parent_invoice_deel_organization_type,
        p.platform_parent_invoice_fintech_invoice_payment_status,
        p.platform_contract_type_main,
        p.platform_currency,
        null as netsuite_currency,
        null as netsuite_journal_entry_id,
        null as netsuite_external_id,
        null as netsuite_transaction_line_id,
        p.platform_amount_usd,
        p.platform_amount,
        ns.netsuite_amount_usd,
        ns.netsuite_amount,
        p.platform_amount_usd - coalesce(ns.netsuite_abs_amount_usd, 0) as diff_platform_minus_netsuite_usd,
        p.platform_amount - coalesce(ns.netsuite_abs_amount, 0) as diff_platform_minus_netsuite,
        null as netsuite_transaction_date,
        ns.netsuite_first_transaction_date,
        ns.netsuite_last_transaction_date,
        p.platform_invoice_issued_at,
        p.platform_invoice_paid_at,
        p.platform_parent_invoice_paid_at,
        p.platform_invoice_updated_at,
        p.platform_credit_note_issued_at,
        ns.netsuite_list_journal_entry_id,
        ns.netsuite_list_external_id,
        ns.netsuite_list_currency

    from platform_child_invoices as p
        left join netsuite_ar_by_invoice as ns on p.platform_invoice_id = ns.netsuite_invoice_id
),

netsuite_only as (
    select
        null as platform_invoice_id,
        ns.invoice_id as netsuite_invoice_id,
        null as platform_parent_invoice_id,
        null as platform_contract_id,
        null as platform_organization_id,
        null as platform_credit_note_invoice_id,
        null as platform_refund_for,
        'netsuite_only' as source,
        null as platform_invoice_type,
        null as platform_payment_method,
        null as platform_invoice_status,
        null as platform_parent_invoice_status,
        null as platform_parent_invoice_deel_organization_type,
        null as platform_parent_invoice_fintech_invoice_payment_status,
        null as platform_contract_type_main,
        null as platform_currency,
        ns.currency as netsuite_currency,
        ns.journal_entry_id as netsuite_journal_entry_id,
        ns.external_id as netsuite_external_id,
        ns.transaction_line_id as netsuite_transaction_line_id,
        null as platform_amount_usd,
        null as platform_amount,
        ns.usd_amount as netsuite_amount_usd,
        ns.lc_amount as netsuite_amount,
        null as diff_platform_minus_netsuite_usd,
        null as diff_platform_minus_netsuite,
        ns.transaction_date as netsuite_transaction_date,
        null as netsuite_first_transaction_date,
        null as netsuite_last_transaction_date,
        null as platform_invoice_issued_at,
        null as platform_invoice_paid_at,
        null as platform_parent_invoice_paid_at,
        null as platform_invoice_updated_at,
        null as platform_credit_note_issued_at,
        null as netsuite_list_journal_entry_id,
        null as netsuite_list_external_id,
        null as netsuite_list_currency

    from netsuite_ar as ns
    where not exists (
        select 1
        from platform_joined_netsuite as j
        where j.platform_invoice_id = ns.invoice_id
    )
),

unioned as (
    select * from platform_joined_netsuite
    union all
    select * from netsuite_only
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['source', 'platform_invoice_id', 'platform_credit_note_invoice_id', 'netsuite_transaction_line_id']) }}
            as unique_key,
        platform_invoice_id,
        netsuite_invoice_id,
        platform_parent_invoice_id,
        platform_contract_id,
        platform_organization_id,
        platform_credit_note_invoice_id,
        platform_refund_for,
        netsuite_transaction_line_id,
        netsuite_journal_entry_id,
        netsuite_external_id,

        -- Strings
        source,
        platform_invoice_type,
        platform_payment_method,
        platform_invoice_status,
        platform_parent_invoice_status,
        platform_parent_invoice_deel_organization_type,
        platform_parent_invoice_fintech_invoice_payment_status,
        platform_contract_type_main,
        platform_currency,
        netsuite_currency,

        -- Numerics
        platform_amount_usd,
        platform_amount,
        netsuite_amount_usd,
        netsuite_amount,
        diff_platform_minus_netsuite_usd,
        diff_platform_minus_netsuite,

        -- Booleans

        -- Date
        netsuite_transaction_date,
        netsuite_first_transaction_date,
        netsuite_last_transaction_date,

        -- Timestamps
        platform_invoice_issued_at,
        platform_invoice_paid_at,
        platform_parent_invoice_paid_at,
        platform_invoice_updated_at,
        platform_credit_note_issued_at,

        -- Semi-structured data
        netsuite_list_journal_entry_id,
        netsuite_list_external_id,
        netsuite_list_currency

    from unioned
)

select *
from final
