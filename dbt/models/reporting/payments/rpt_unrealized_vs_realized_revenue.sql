-- rpt_unrealized_vs_realized_revenue.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
) }}

with pending_last_month as (
    select
        to_char(inv.issued_at, 'YYYY-MM') as mth,
        (mth || '-01'),
        trim(split_part(inv.description, 'for contract ', 2)) as contract_oid,
        inv.organization_id,
        round(sum(inv.amount_usd)) as pending_rev_previous_month
    from {{ ref('int_child_invoices') }} as inv
    where
        to_char(inv.issued_at, 'YYYY') = to_char(current_date(), 'YYYY')
        and inv.contract_id = -208
        and inv.status in ('pending')
    group by 1, 2, 3, 4
),

paid_1_mth_ago as (
    select
        to_char(inv.issued_at, 'YYYY-MM') as mth,
        trim(split_part(inv.description, 'for contract ', 2)) as contract_oid,
        inv.organization_id,
        round(sum(inv.amount_usd)) as paid_rev_1_month_ago
    from {{ ref('int_child_invoices') }} as inv
    where
        to_char(inv.issued_at, 'YYYY-MM') = to_char(current_date() - interval '2 months', 'YYYY-MM')
        and inv.contract_id = -208
        and inv.status in ('paid')
    group by 1, 2, 3
),

paid_2_mths_ago as (
    select
        to_char(inv.issued_at, 'YYYY-MM') as mth,
        trim(split_part(inv.description, 'for contract ', 2)) as contract_oid,
        inv.organization_id,
        round(sum(inv.amount_usd)) as paid_rev_2_months_ago
    from {{ ref('int_child_invoices') }} as inv
    where
        to_char(inv.issued_at, 'YYYY-MM') = to_char(current_date() - interval '3 months', 'YYYY-MM')
        and inv.contract_id = -208
        and inv.status in ('paid')
    group by 1, 2, 3
),

final_q as (
    select
        ap.mth,
        ap.organization_id,
        fc.contract_type,
        case when to_char(fc.effective_date, 'YYYY-MM') = to_char(current_date() - interval '1 month', 'YYYY-MM') then 1 else 0 end as is_new,
        sum(ap.pending_rev_previous_month) as pending_rev_previous_month,
        sum(mp.paid_rev_1_month_ago) as paid_rev_1_month_ago,
        sum(fp.paid_rev_2_months_ago) as paid_rev_2_months_ago
    from pending_last_month as ap
        inner join {{ ref('int_contracts') }} as fc on ap.contract_oid = fc.contract_oid
        left join
            paid_1_mth_ago as mp
            on ap.contract_oid = mp.contract_oid and to_char((mp.mth || '-01')::date + interval '1 month', 'YYYY-MM') = ap.mth
        left join
            paid_2_mths_ago as fp
            on ap.contract_oid = fp.contract_oid and to_char((fp.mth || '-01')::date + interval '2 month', 'YYYY-MM') = ap.mth
    group by 1, 2, 3, 4
    order by 4 desc
),

final_q2 as (
    select
        fq.mth,
        fq.organization_id,
        case
            when fq.is_new = 1 then 'New contract'
            when fq.paid_rev_1_month_ago is null and fq.paid_rev_2_months_ago is null then 'Not paid in the previous 2 months'
            when fq.paid_rev_1_month_ago is null and fq.paid_rev_2_months_ago is not null then 'Previous month not paid; 2 months ago paid'
            when fq.paid_rev_1_month_ago is not null and fq.paid_rev_2_months_ago is null then 'Previous month paid; 2 months ago not paid'
            when fq.paid_rev_1_month_ago is not null and fq.paid_rev_2_months_ago is not null then 'Previous month paid; 2 months ago paid'
            else 'no new'
        end as category,
        sum(fq.pending_rev_previous_month) as pending_revenue_amount,
        sum(sum(fq.pending_rev_previous_month)) over (partition by fq.mth) as total_pending_revenue_for_a_given_month
    from final_q as fq
        inner join {{ ref('dim_organization') }} as org on fq.organization_id = org.organization_id
    group by 1, 2, 3
    order by 1 desc, 3
),

monthly_contractor_paid_revenue as (
    select
        date_trunc('month', r.revenue_date) as revenue_month,
        r.organization_id,
        s.revenue_category,
        sum(r.revenue_in_usd) as revenue_paid
    from {{ ref('fact_revenues') }} as r
        left join {{ ref('dim_revenue_stream') }} as s
            on r.revenue_stream_id = s.revenue_stream_id
    group by 1, 2, 3
    order by 1 desc
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['try_to_date(concat(p.mth, ''-01''))', 'p.organization_id', 'r.revenue_category', 'p.category']) }}
            as unique_key,
        try_to_date(concat(p.mth, '-01')) as month,
        p.organization_id,
        r.revenue_category,
        p.category,
        p.pending_revenue_amount,
        coalesce(r.revenue_paid, 0) as paid_revenue_amount
    from final_q2 as p
        left join monthly_contractor_paid_revenue as r
            on
                p.mth || '-01' = r.revenue_month
                and p.organization_id = r.organization_id
    where try_to_date(concat(p.mth, '-01')) < date_trunc('month', current_date)
)

select *
from final
