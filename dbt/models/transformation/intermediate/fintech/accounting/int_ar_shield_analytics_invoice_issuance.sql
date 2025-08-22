-- int_ar_shield_analytics_invoice_issuance

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with shield_agg as (
    select
        shield_child_invoice_id,
        sum(amount) as amount_lc_sum,
        sum(amount_usd) as amount_usd_sum
    from {{ ref('int_fintech_child_invoices') }}
    group by shield_child_invoice_id
),

shield_invoice_match as (
    select
        ns.unique_key,
        ns.invoice_id,
        ns.amount_lc,
        ns.amount_usd,
        ns.posting_date,
        ns.amount_lc + shield_agg.amount_lc_sum as diff_lc,
        ns.amount_usd + shield_agg.amount_usd_sum as diff_usd,
        ns.analytics_ns_mapping,
        case
            when
                abs(diff_lc) < 1
                and abs(diff_usd) < 1
                then 'Case 01.01: Amount Match (LC & USD)'

            when
                abs(diff_lc) < 1
                and abs(diff_usd) >= 1
                then 'Case 01.02: Amount Match (LC) USD Not Matching'

            when
                shield_agg.shield_child_invoice_id is not null
                and (
                    abs(diff_lc) >= 1
                    or abs(diff_usd) >= 1
                )
                then 'Case 02:01 Amount Mismatch'
        end as match_case_description
    from {{ ref('int_netsuite_transaction_lines_ar_analytics_mapping') }} as ns
        left join shield_agg
            on ns.invoice_id = shield_agg.shield_child_invoice_id
    where ns.analytics_ns_mapping = 'h. shield_analytics_invoice_issuance'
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

    from shield_invoice_match
)

select * from final
