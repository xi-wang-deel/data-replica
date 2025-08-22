-- int_ar_analytics_invoice_issuance

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with create_cases as (
    select
        ns.unique_key,
        ns.invoice_id,
        ns.amount_lc,
        ns.amount_usd,
        ns.amount_lc + ci.amount as diff_lc,
        ns.amount_usd + ci.amount_usd as diff_usd,
        ns.analytics_ns_mapping,
        case
            when
                abs(diff_lc) < 1
                and abs(diff_usd) < 1
                then 'Case 01.01 Amount Match (LC & USD)'

            when
                abs(diff_lc) < 1
                and (abs(diff_usd) / ci.amount_usd) > 0.03
                then 'Case 01.02.01: Amount Match (LC) USD Not Matching by > 3%'

            when
                abs(diff_lc) < 1
                and (abs(diff_usd) / ci.amount_usd) <= 0.03
                then 'Case 01.02.02: Amount Match (LC) USD Not Matching by < 3%'

            when
                ci.invoice_id is not null
                and (abs(diff_lc) >= 1 or abs(diff_usd) >= 1)
                then 'Case 02:01 Amount Mismatch'
        end as match_case_description,
        ns.posting_date

    from {{ ref('int_netsuite_transaction_lines_ar_analytics_mapping') }} as ns
        left join {{ ref('int_fintech_child_invoices') }} as ci
            on ns.invoice_id = ci.invoice_id
    where ns.analytics_ns_mapping = 'g. analytics_invoice_issuance'
),


final as (
    select
        -- Unique Key
        unique_key,

        --IDs
        invoice_id,

        --Strings
        analytics_ns_mapping,
        match_case_description,

        --Numerics
        amount_lc,
        amount_usd,
        diff_lc,
        diff_usd,

        --Dates
        posting_date

    from create_cases
)

select * from final
