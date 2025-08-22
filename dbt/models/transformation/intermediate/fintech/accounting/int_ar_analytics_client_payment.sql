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
        payment_amount_usd
    from {{ ref('int_fintech_parent_invoices') }}
),

client_payment_match as (
    select
        ns.unique_key,
        ns.invoice_id,
        ns.amount_lc,
        ns.amount_usd,
        ns.posting_date,
        ns.analytics_ns_mapping,
        ns.amount_lc + pi.payment_amount as diff_lc,
        ns.amount_usd + pi.payment_amount_usd as diff_usd,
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
                then 'Case 02:01 Amount Mismatch'
        end as match_case_description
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

        --Numerics
        amount_lc,
        amount_usd,
        diff_lc,
        diff_usd,

        --Strings
        analytics_ns_mapping,
        match_case_description,

        --Dates
        posting_date

    from client_payment_match
)

select * from final
