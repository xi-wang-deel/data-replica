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
    select distinct
        invoice_id,
        payment_amount,
        payment_amount_usd,
        transaction_created_at
    from {{ ref('int_fintech_parent_invoices') }}
),

client_payment_match as (
    select
        ns.unique_key,
        ns.invoice_id,
        ns.transaction_line_invoice_id,
        ns.journal_entry_id,
        ns.transaction_id,
        ns.reconciliation_id,
        ns.external_id,
        ns.analytics_ns_mapping,
        ns.memo,
        ns.amount_lc,
        ns.amount_usd,
        ns.amount_lc + pi.payment_amount as diff_lc,
        ns.amount_usd + pi.payment_amount_usd as diff_usd,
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
    from {{ ref('int_netsuite_transaction_lines_ar_analytics_mapping') }} as ns
        left join parent_invoices as pi
            on ns.invoice_id = pi.invoice_id
    where ns.analytics_ns_mapping = 'e. analytics_client_payment'
),

final as (
    select
        -- Unique Key
        unique_key,

        --IDs
        invoice_id,
        transaction_line_invoice_id,
        journal_entry_id,
        transaction_id,
        reconciliation_id,
        external_id,

        --Numerics
        amount_lc,
        amount_usd,
        diff_lc,
        diff_usd,

        --Booleans
        is_same_year,
        is_same_quarter,

        --Strings
        analytics_ns_mapping,
        match_case_description,
        memo,

        --Dates
        posting_date,
        platform_date,
        transaction_created_at,
        reversal_date

    from client_payment_match
)

select * from final
