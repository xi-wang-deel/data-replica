--int_revops_monthly_revenues.sql
{{ config(
    materialized = 'view',
    schema = 'sales',
    tags = ['hourly'],
    enabled = false
  )
}}

with fact_revenues as (
    select
        r.revenue_date,
        r.organization_id,
        rs.revenue_category,
        r.is_new_contract,
        r.contract_id,
        rs.is_mrr,
        r.revenue_in_usd

    from {{ ref('fact_revenues_base') }} as r
        left join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on r.revenue_stream_id = rs.revenue_stream_id
    where
        rs.revenue_category in ('EOR', 'Contractor fees', 'Deel shield', 'Premium', 'EOR immigration fees', 'Background Checks Fee', 'PEO Revenues')
        or (
            rs.revenue_category = 'Global payroll'
            and rs.revenue_stream = 'platformFee'
        )

),

final as (
    select
        date_trunc('month', revenue_date) as analysed_month,
        date_trunc('year', revenue_date) as analysed_year,
        organization_id,
        case
            when revenue_category = 'EOR' then 'EOR'
            when revenue_category = 'Contractor fees' then 'IC'
            when revenue_category = 'Deel shield' then 'Shield'
            when revenue_category = 'Premium' then 'Deel Premium'
            when revenue_category = 'Global payroll' then 'GP Platform Fee'
            when revenue_category = 'PEO Revenues' then 'PEO'
            else revenue_category
        end as revenue_category_aggregation,
        count(distinct contract_id) as count_contracts,
        sum(case
            when is_new_contract = true then revenue_in_usd
            else 0
        end) as new_revenue,
        sum(case
            when is_mrr = true then revenue_in_usd
            else 0
        end) as mrr,
        sum(revenue_in_usd) as total_revenue,
        sum(case
            when date_part('day', current_date()) >= date_part('day', revenue_date) and is_mrr = true
                then revenue_in_usd
            else 0
        end) as mtd_mrr,
        lag(mrr, 1, 0) over (partition by organization_id, revenue_category_aggregation order by analysed_month) as last_month_mrr,
        lag(mrr, 2, 0) over (partition by organization_id, revenue_category_aggregation order by analysed_month) as two_month_mrr,
        sum(total_revenue)
            over (partition by organization_id, revenue_category_aggregation, analysed_year order by analysed_month)
            as yearly_revenue

    from fact_revenues

    group by 1, 2, 3, 4
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['analysed_month', 'organization_id', 'revenue_category_aggregation']) }} as unique_key
from final
