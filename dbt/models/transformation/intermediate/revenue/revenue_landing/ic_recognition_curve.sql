--ic_recognition_curve.sql
{{ config(
    materialized = 'view',
    schema = 'revenue',
    tags = ['daily']
)
}}

with days_to_pay as (
    select
        datediff('day', date_trunc('month', r.revenue_date), r.sales_revenue_date::date) as days,
        r.new_revenue_stream,
        sum(r.revenue_in_usd) as revenue
    from {{ ref('fact_revenues_base') }} as r
        left join {{ ref('int_contracts') }} as c
            on r.contract_id = c.contract_id
    where
        date_trunc('month', r.revenue_date) between dateadd('month', -4, date_trunc('month', current_date)) and dateadd(
            'month', -2, date_trunc('month', current_date)
        )
        and r.new_revenue_stream in ('Contractor Monthly Fee', 'Deel Shield Monthly Fee')
    group by all
),

recognition_curve as ( -- Estimated, based on past 3 month, the cumulative recognition curve based on paid_at
    select
        days,
        new_revenue_stream,
        div0(sum(revenue) over (partition by new_revenue_stream order by days), sum(revenue) over (partition by new_revenue_stream))
            as perc_revenue_realized
    from days_to_pay
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['days', 'new_revenue_stream']) }} as unique_key
from recognition_curve
