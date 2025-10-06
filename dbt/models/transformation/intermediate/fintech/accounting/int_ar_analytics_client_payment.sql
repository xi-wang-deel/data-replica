--int_ar_analytics_client_payment

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with parent_invoices as (
    select
        invoice_id,
        sum(payment_amount) as payment_amount,
        sum(payment_amount_usd) as payment_amount_usd,
        sum(fintech_revenue) as fintech_revenue,
        sum(fintech_revenue_usd) as fintech_revenue_usd,
        sum(deel_fee) as deel_fee,
        sum(deel_fee_usd) as deel_fee_usd,
        sum(fintech_cost_reconciliation) as fintech_cost_reconciliation,
        sum(fintech_cost_reconciliation_usd) as fintech_cost_reconciliation_usd,
        sum(outstanding_balance_payment) as outstanding_balance_payment,
        sum(outstanding_balance_payment_usd) as outstanding_balance_payment_usd,
        min(transaction_created_at) as transaction_created_at
    from {{ ref('int_fintech_parent_invoices') }}
    group by all
),

netsuite_grouped as (
    select
        invoice_id,
        array_to_string(array_agg(distinct analytics_ns_mapping), ', ') as analytics_ns_mapping,
        array_to_string(array_agg(distinct transaction_line_memo), ', ') as transaction_line_memo,
        array_to_string(array_agg(distinct transaction_line_invoice_id), ', ') as transaction_line_invoice_id,
        array_to_string(array_agg(distinct journal_entry_id), ', ') as journal_entry_id,
        array_to_string(array_agg(distinct transaction_id), ', ') as transaction_id,
        array_to_string(array_agg(distinct reconciliation_id), ', ') as reconciliation_id,
        array_to_string(array_agg(distinct external_id), ', ') as external_id,
        sum(amount_lc) as amount_lc,
        sum(amount_usd) as amount_usd,
        min(posting_date) as posting_date,
        min(transaction_created_at) as transaction_created_at,
        min(reversal_date) as reversal_date
    from {{ ref('int_netsuite_transaction_lines_ar_analytics_mapping') }}
    where analytics_ns_mapping = 'e. analytics_client_payment'
    group by invoice_id
),

client_payment_match as (
    select
        ns.invoice_id,
        ns.transaction_line_invoice_id,
        ns.journal_entry_id,
        ns.transaction_id,
        ns.reconciliation_id,
        ns.external_id,
        ns.analytics_ns_mapping,
        ns.transaction_line_memo,
        ns.amount_lc,
        ns.amount_usd,
        pi.payment_amount,
        pi.payment_amount_usd,
        pi.fintech_revenue,
        pi.fintech_revenue_usd,
        pi.deel_fee,
        pi.deel_fee_usd,
        pi.fintech_cost_reconciliation,
        pi.fintech_cost_reconciliation_usd,
        pi.outstanding_balance_payment,
        pi.outstanding_balance_payment_usd,
        coalesce(ns.amount_lc, 0)
        - coalesce(pi.payment_amount, 0)
        + coalesce(pi.fintech_revenue, 0)
        + coalesce(pi.deel_fee, 0)
        + coalesce(pi.fintech_cost_reconciliation, 0)
        + coalesce(pi.outstanding_balance_payment, 0) as diff_lc,
        coalesce(ns.amount_usd, 0)
        - coalesce(pi.payment_amount_usd, 0)
        + coalesce(pi.fintech_revenue_usd, 0)
        + coalesce(pi.deel_fee_usd, 0)
        + coalesce(pi.fintech_cost_reconciliation_usd, 0)
        + coalesce(pi.outstanding_balance_payment_usd, 0) as diff_usd,
        (extract(year from cast(pi.transaction_created_at as timestamp)) = extract(year from ns.posting_date))
            as is_same_year,
        (
            extract(year from cast(pi.transaction_created_at as timestamp)) = extract(year from ns.posting_date)
            and extract(quarter from cast(pi.transaction_created_at as timestamp)) = extract(quarter from ns.posting_date))
            as is_same_quarter,
        case
            when
                abs(diff_lc) < 1
                and abs(diff_usd) < 1
                then 'Case 01.01 Amount Match (LC & USD)'

            when
                abs(diff_lc) < 1
                and (abs(diff_usd) / nullif(pi.payment_amount_usd, 0)) > 0.03
                then 'Case 01.02.01: Amount Match (LC) USD Not Matching by > 3%'

            when
                abs(diff_lc) < 1
                and (abs(diff_usd) / nullif(pi.payment_amount_usd, 0)) <= 0.03
                then 'Case 01.02.02: Amount Match (LC) USD Not Matching by < 3%'

            when
                pi.invoice_id is not null
                and (
                    abs(diff_lc) >= 1
                    or abs(diff_usd) >= 1
                )
                then 'Case 02.01 Amount Mismatch'
        end as match_case_description,
        ns.posting_date,
        pi.transaction_created_at as platform_date,
        ns.transaction_created_at,
        ns.reversal_date
    from netsuite_grouped as ns
        left join parent_invoices as pi
            on ns.invoice_id = pi.invoice_id
),

final as (
    select
        -- Unique Key
        invoice_id,

        --IDs
        transaction_line_invoice_id,
        journal_entry_id,
        transaction_id,
        reconciliation_id,
        external_id,

        --Numerics
        amount_lc,
        amount_usd,
        payment_amount,
        payment_amount_usd,
        fintech_revenue,
        fintech_revenue_usd,
        deel_fee,
        deel_fee_usd,
        fintech_cost_reconciliation,
        fintech_cost_reconciliation_usd,
        outstanding_balance_payment,
        outstanding_balance_payment_usd,
        diff_lc,
        diff_usd,

        --Booleans
        is_same_year,
        is_same_quarter,

        --Strings
        analytics_ns_mapping,
        match_case_description,
        transaction_line_memo,

        --Dates
        posting_date,
        platform_date,
        transaction_created_at,
        reversal_date

    from client_payment_match
)

select * from final
