-- int_netsuite_transaction_lines_ar_analytics_mapping

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with payin_failed_and_returned_payin as (
    select distinct reconciliation_id_payin
    from {{ ref('int_fintech_payin_failed_and_returned') }}
),

payin_failed_and_returned_return as (
    select distinct reconciliation_id_return
    from {{ ref('int_fintech_payin_failed_and_returned') }}
),

treasury_reconciliations as (
    select *
    from {{ ref('int_treasury_reconciliations') }}
),

parent_invoices as (
    select distinct invoice_id
    from {{ ref('int_fintech_parent_invoices') }}
),

payment_statements_failed_cancelled as (
    select invoice_id
    from {{ ref('int_payment_statements') }}
    where status in ('failed', 'cancelled')
),

payment_statements as (
    select invoice_id
    from {{ ref('int_payment_statements') }}
),

fintech_child_invoices as (
    select invoice_id
    from {{ ref('int_fintech_child_invoices') }}
),

fintech_child_invoices_shield as (
    select distinct shield_child_invoice_id as invoice_id
    from {{ ref('int_fintech_child_invoices') }}
),

child_invoices as (
    select
        invoice_id,
        is_written_off,
        status,
        parent_invoice_id
    from {{ ref('int_child_invoices') }}
),

netsuite_transaction_lines as (
    select *
    from {{ ref('int_netsuite_transaction_lines') }}
    where account_number = '131001' -- Account receivable to track
),

credit_notes as (
    select *
    from {{ ref('int_credit_notes') }}
),

org as (
    select *
    from {{ ref('base_organization') }}
),


/*
This CTE serve to identify JEs with 0 net impact, 0 LC net impact or 0 USD net impact
*/
net_impact as (
    select
        journal_entry_id,
        case
            when sum(lc_amount) = 0 and sum(usd_amount) = 0 then 'a.1 JEs with 0 net impact'
            when sum(lc_amount) = 0 and sum(usd_amount) != 0 then 'a.2 JEs with 0 LC net impact'
            when sum(lc_amount) != 0 and sum(usd_amount) = 0 then 'a.3 JEs with 0 USD net impact'
        end as analytics_ns_mapping
    from netsuite_transaction_lines
    where reversal_date is null
    group by all
),

final as (
    select
        -- Primary Key
        ns.unique_key,

        -- IDs
        ns.invoice_id,
        ns.transaction_line_invoice_id,
        ns.journal_entry_id,
        ns.transaction_id,
        ns.manual_transaction_pair_id,
        ns.reconciliation_id,
        ns.external_id,
        ns.organization_id,
        r.deel_platform_id,
        r.sender_id,
        r.receiver_id,
        ns.original_credited_invoice_id,

        -- Strings
        case
            when ni.analytics_ns_mapping is not null then ni.analytics_ns_mapping
            when ns.reversal_date is not null then 'a. reversed_line'
            when ns.manual_transaction_pair_id is not null and ns.is_manual_transaction_matching = true then 'a.4.1 manual_matching_true'
            when ns.manual_transaction_pair_id is not null and ns.is_manual_transaction_matching = false then 'a.4.2 manual_matching_false'
            when substr(ns.journal_entry_id, 0, 6) = 'JEZAGP' then 'a.99 PaySpace JE'
            when (ns.invoice_id is null and ns.reconciliation_id is null) then 'b. line_missing_info'
            when
                (ns.usd_amount > 0 and pfr.reconciliation_id_payin is not null)
                or (ns.usd_amount < 0 and pfrbis.reconciliation_id_return is not null)
                then 'c. analytics_mapped_return'
            when r.return_id is not null and substr(ns.journal_entry_id, 0, 5) = 'JEPMP' then 'd.0 unmapped_return PayGroup'
            when r.return_id is not null then 'd. unmapped_return'
            when p.invoice_id is not null then 'e. analytics_client_payment'
            when pfc.invoice_id is not null then 'f0. payment_failed_cancelled_invoice'
            when pbis.invoice_id is not null then 'f1. not_analytics_client_payment'
            when (ns.usd_amount > 0 and cbis.invoice_id is not null and cbis.is_written_off = true) then 'f2.1 writting_off_child_invoice'
            when
                (ns.usd_amount > 0 and cn.invoice_id is not null and cn.status in ('processed') and cn.parent_invoice_id is null)
                then 'f2.2 parentless_credit_notes'
            when
                (ns.usd_amount > 0 and cbis.invoice_id is not null and cbis.status = 'credited' and cbis.parent_invoice_id is null)
                then 'f2.3 crediting_parentless_child_invoice'
            when
                (ns.usd_amount > 0 and cbis.invoice_id is not null and cbis.status in ('failed', 'cancelled') and cbis.parent_invoice_id is not null)
                then 'f2.4 reversing_failed_cancelled_child'
            when
                (ns.usd_amount > 0 and cbis.invoice_id is not null and cbis.status in ('failed', 'cancelled') and cbis.parent_invoice_id is null)
                then 'f2.5 reversing_failed_cancelled_parentless_child'
            when (ns.usd_amount > 0 and cbis.invoice_id is not null) then 'f2.6 payment_with_child_id'
            when
                (ns.usd_amount > 0 and ns.reconciliation_id is not null and r.deel_platform_type is not null)
                then 'f3. payment_tms_invoice_id_ok'
            when (ns.usd_amount > 0 and ns.invoice_id is null) then 'f4. payment_with_no_invoice_id'
            when (ns.usd_amount < 0 and c.invoice_id is not null) then 'g. analytics_invoice_issuance'
            when
                (ns.usd_amount < 0 and cbis.invoice_id is not null and cbis.status = 'credited' and cbis.parent_invoice_id is null)
                then 'g.2 invoice_issuance_of_credited_parentless_child'
            when
                (ns.usd_amount < 0 and cbis.invoice_id is not null and cbis.status in ('failed', 'cancelled') and cbis.parent_invoice_id is not null)
                then 'g.3 invoice_issuance_of_failed_cancelled_child'
            when
                (ns.usd_amount < 0 and cbis.invoice_id is not null and cbis.status in ('failed', 'cancelled') and cbis.parent_invoice_id is null)
                then 'g.4 invoice_issuance_of_failed_cancelled_parentless_child'
            when (ns.usd_amount < 0 and cbis.invoice_id is not null and cbis.status = 'pending') then 'g.5 invoice_issuance_of_pending_child'
            when (ns.usd_amount < 0 and csh.invoice_id is not null) then 'h. shield_analytics_invoice_issuance'
            when (ns.usd_amount < 0 and cbis.invoice_id is not null) then 'i. other_invoice_issuance'
            when (ns.usd_amount < 0 and ns.invoice_id is null and ns.reconciliation_id is not null) then 'j. negative_ar_no_invoice_with_rec'
            when (ns.usd_amount < 0 and ns.invoice_id is not null) then 'k. negative_ar_unrec_invoice'
            else 'l. other'
        end as analytics_ns_mapping,
        ns.transaction_line_memo,
        ns.created_by_email,
        ns.transaction_subsidiary_name,
        r.deel_platform_type as tms_platform_type,
        r.explanation as tms_explanation,
        o.name as organization_name,
        cn.status as credit_note_status,
        cn.type as credit_note_type,

        -- Numerics
        ns.lc_amount as amount_lc,
        ns.usd_amount as amount_usd,

        -- Booleans
        ns.is_manual_transaction_matching,

        -- Dates
        ns.posting_date,
        ns.transaction_created_at,
        ns.reversal_date

    from netsuite_transaction_lines as ns
        left join net_impact as ni
            on ns.journal_entry_id = ni.journal_entry_id
        left join payin_failed_and_returned_payin as pfr
            on ns.reconciliation_id = pfr.reconciliation_id_payin
        left join payin_failed_and_returned_return as pfrbis
            on ns.reconciliation_id = pfrbis.reconciliation_id_return
        left join treasury_reconciliations as r
            on ns.reconciliation_id = r.reconciliation_id
        left join parent_invoices as p
            on ns.invoice_id = p.invoice_id
        left join payment_statements_failed_cancelled as pfc
            on ns.invoice_id = pfc.invoice_id
        left join payment_statements as pbis
            on ns.invoice_id = pbis.invoice_id
        left join fintech_child_invoices as c
            on ns.invoice_id = c.invoice_id
        left join fintech_child_invoices_shield as csh
            on ns.invoice_id = csh.invoice_id
        left join child_invoices as cbis
            on ns.invoice_id = cbis.invoice_id
        left join credit_notes as cn
            on ns.invoice_id = cn.invoice_id
        left join org as o
            on ns.organization_id = o.organization_id
    where ns.account_number = '131001' -- Account receivable to track
)

select * from final
