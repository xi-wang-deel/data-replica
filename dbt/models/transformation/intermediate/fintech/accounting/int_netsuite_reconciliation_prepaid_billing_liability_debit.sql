-- int_netsuite_reconciliation_prepaid_billing_liability_debit

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with load_netsuite as (
    select *
    from {{ ref('int_netsuite_transaction_lines') }}
    where
        account_number in ('210243')
        and reversal_date is null
        and usd_amount < 0
),

int_fintech_parent_invoices as (
    select *
    from {{ ref('int_fintech_parent_invoices') }}
),

int_payment_statements as (
    select *
    from {{ ref('int_payment_statements') }}
),

int_child_invoices as (
    select *
    from {{ ref('int_child_invoices') }}
),

int_refund_statements as (
    select *
    from {{ ref('int_refund_statements') }}
),

netsuite_agg_journal_entry as (
    select
        invoice_id,
        journal_entry_id,
        reconciliation_id,
        transaction_id,
        external_id_prefix,
        transaction_date,
        posting_date,
        sum(usd_amount) as usd_amount,
        sum(lc_amount) as lc_amount
    from load_netsuite
    group by all
),

netsuite_client_payments as (
    select
        invoice_id as ns_invoice_id,
        array_agg(distinct external_id_prefix)[0]::string as ns_external_id_prefix,
        array_agg(distinct journal_entry_id) as ns_journal_entry_id_array,
        array_agg(distinct reconciliation_id) as ns_reconciliation_id_array,
        array_agg(distinct transaction_id) as ns_transaction_id_array,
        sum(usd_amount) as ns_amount_usd,
        sum(lc_amount) as ns_amount_lc,
        min(transaction_date) as ns_transaction_date,
        min(posting_date) as ns_posting_date,
        min(reversal_date) as ns_reversal_date

    from load_netsuite
    group by all
),

platform_funding_statements as (
    select
        p.invoice_id,
        s.fee_credit_applied * div0(s.amount_usd, s.amount) * -1 as amount_usd,
        s.fee_credit_applied * -1 as amount_lc,
        s.type as invoice_type,
        p.reconciliation_id,
        p.transaction_created_at as tms_transaction_at,
        p.paid_at,
        p.money_received_at,
        p.issued_at

    from int_fintech_parent_invoices as p
        left join int_payment_statements as s
            on p.invoice_id = s.invoice_id
    where
        abs(s.fee_credit_applied) > 0
),


joined_client_payment as (
    select
        -- IDs
        p.invoice_id,
        ns.ns_invoice_id,
        ns.ns_journal_entry_id_array,
        ns.ns_reconciliation_id_array,
        ns.ns_transaction_id_array,
        p.reconciliation_id,

        -- Strings
        lower(p.invoice_type) as source,
        ns.ns_external_id_prefix,

        -- Numerics
        p.amount_usd,
        p.amount_lc,
        ns.ns_amount_usd,
        ns.ns_amount_lc,
        abs(round(p.amount_lc - coalesce(ns.ns_amount_lc, 0), 2)) as diff_lc,
        abs(round(p.amount_usd - coalesce(ns.ns_amount_usd, 0), 2)) as diff_usd,

        -- Booleans
        iff(p.reconciliation_id is not null, true, false) as is_tms_reconciled,
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        false as is_child_invoice,
        false as is_refund_statement,
        false as not_paid_processing_ps,
        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,
        -- Timestamps
        p.tms_transaction_at,
        p.paid_at,
        p.money_received_at,
        p.issued_at

    from platform_funding_statements as p
        left join netsuite_client_payments as ns
            on try_to_number(ns.ns_invoice_id) = p.invoice_id
),

unioned_platform as (
    select *
    from joined_client_payment
),

netsuite_transaction_in_platform as (
    select f.value::string as ns_transaction_id
    from unioned_platform as u,
        lateral flatten(input => u.ns_transaction_id_array) as f
),

transaction_netsuite_only as (
    select
        -- IDs
        null as invoice_id,
        ns.invoice_id as ns_invoice_id,
        to_array(ns.journal_entry_id) as ns_journal_entry_id_array,
        to_array(ns.reconciliation_id) as ns_reconciliation_id_array,
        to_array(ns.transaction_id) as ns_transaction_id_array,
        null as reconciliation_id,

        -- Strings
        'netsuite_only' as source,
        ns.external_id_prefix as ns_external_id_prefix,

        -- Numerics
        null as amount_usd,
        null as amount_lc,
        ns.usd_amount as ns_amount_usd,
        ns.lc_amount as ns_amount_lc,
        abs(round(0 - coalesce(ns_amount_lc, 0), 2)) as diff_lc,
        abs(round(0 - coalesce(ns_amount_usd, 0), 2)) as diff_usd,

        -- Booleans
        null as is_tms_reconciled,
        null as is_amount_consistent,
        ci.invoice_id is not null as is_child_invoice,
        rs.invoice_id is not null as is_refund_statement,
        ps.status not in ('paid', 'processing') as not_paid_processing_ps,
        -- Dates
        ns.transaction_date as ns_transaction_date,
        ns.posting_date as ns_posting_date,
        -- Timestamps
        null as tms_transaction_at,
        null as paid_at,
        null as money_received_at,
        null as issued_at

    from netsuite_agg_journal_entry as ns
        left join netsuite_transaction_in_platform as t
            on ns.transaction_id = t.ns_transaction_id
        left join int_child_invoices as ci
            on ns.invoice_id = ci.invoice_id
        left join int_refund_statements as rs
            on ns.invoice_id = rs.invoice_id
        left join int_payment_statements as ps
            on ns.invoice_id = ps.invoice_id
    where t.ns_transaction_id is null
),

unioned_platform_and_netsuite as (
    select * from transaction_netsuite_only
    union all
    select * from unioned_platform
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ns_invoice_id','invoice_id','ns_journal_entry_id_array']) }} as unique_key,
        coalesce(ns_invoice_id, invoice_id) as invoice_id,
        coalesce(ns_reconciliation_id_array[0]::string, reconciliation_id) as reconciliation_id,
        ns_journal_entry_id_array[0]::string as ns_journal_entry_id,
        ns_transaction_id_array[0]::string as ns_transaction_id,
        -- Strings
        source,
        ns_external_id_prefix,
        case
            when is_tms_reconciled = false then '03.02 match with issues: not tms reconciled'
            when ns_journal_entry_id_array is null then '03.01 platform only: missing in ns'
            when source = 'netsuite_only' and is_child_invoice = true then '04.02 netsuite only: invoice is child invoice'
            when source = 'netsuite_only' and is_refund_statement = true then '04.02 netsuite only: invoice is refund statement'
            when source = 'netsuite_only' and not_paid_processing_ps = true then '04.03 netsuite only: not paid payment statement'
            when source = 'netsuite_only' then '04.00 netsuite only'
            when abs(diff_usd) <= 1 and abs(diff_lc) <= 1 then '01.01 match without issues: lc and usd amount matching'
            when abs(diff_lc) <= 1 then '01.02 match with issues: lc amount matching '
            when abs(diff_usd) <= 1 then '01.02 match with issues: usd amount matching'
            when abs(diff_usd) > 1 and abs(diff_lc) > 1 then '02.01 match with issues: amount not matching'
            else '99: other'
        end as match_case_subtype,
        case
            when left(match_case_subtype, 2) = '01' then '01. match without issues'
            when left(match_case_subtype, 2) = '02' then '02. match with issues'
            when left(match_case_subtype, 2) = '03' then '03. platform only'
            when left(match_case_subtype, 2) = '04' then '04. netsuite only'
        end as match_case_type,

        -- Numerics
        amount_usd,
        amount_lc,
        ns_amount_usd,
        ns_amount_lc,
        diff_lc,
        diff_usd,

        -- Dates
        ns_transaction_date,
        ns_posting_date,
        -- Timestamps
        tms_transaction_at,
        paid_at,
        money_received_at,
        issued_at,

        -- Semi-structured data
        ns_journal_entry_id_array,
        ns_reconciliation_id_array,
        ns_transaction_id_array

    from unioned_platform_and_netsuite
    qualify row_number() over (partition by unique_key order by issued_at desc) = 1
)

select *
from final
