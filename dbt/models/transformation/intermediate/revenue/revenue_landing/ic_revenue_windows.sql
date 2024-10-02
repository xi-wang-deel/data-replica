--ic_revenue_windows.sql
{{ config(
    materialized = 'view',
    schema = 'revenue',
    tags = ['daily']
)
}}

with revenue as ( -- Gets only revenues
    select
        date_trunc('month', r.revenue_date) as revenue_month,
        r.contract_id,
        c.contract_type,
        r.new_revenue_stream,
        sum(r.revenue_in_usd) as revenue_in_usd
    from {{ ref('fact_revenues_base') }} as r
        left join {{ ref('int_contracts') }} as c
            on r.contract_id = c.contract_id
    where
        r.new_revenue_stream in ('Contractor Monthly Fee', 'Deel Shield Monthly Fee')
        --we just use date from last 3 months on revenue landing
    group by all
),

month_spine as ( -- Constructs a monthly date spine
    select distinct date_trunc(month, date) as revenue_month
    from {{ ref('int_date') }}
),

spine as ( -- Cross join monthly spine with contracts
    select distinct
        month_spine.revenue_month as revenue_month,
        revenue.contract_id::integer as contract_id,
        revenue.new_revenue_stream
    from month_spine
        cross join revenue
    where
        month_spine.revenue_month < current_date
),

consolidated as ( -- Joins the monthly revenue in the monthly spine, all months are populated with their respective contract revenue
    select
        s.revenue_month,
        s.contract_id,
        'Contractor Monthly Fee' as new_revenue_stream,
        sum(r.revenue_in_usd) as revenue_in_usd
    from spine as s
        left join revenue as r
            on
                s.contract_id = r.contract_id
                and s.revenue_month = r.revenue_month
                and s.new_revenue_stream = 'Contractor Monthly Fee'
                and r.new_revenue_stream = 'Contractor Monthly Fee'
    group by all

    union all

    select
        s.revenue_month,
        s.contract_id,
        'Deel Shield Monthly Fee' as new_revenue_stream,
        sum(r.revenue_in_usd) as revenue_in_usd
    from spine as s
        left join revenue as r
            on
                s.contract_id = r.contract_id
                and s.revenue_month = r.revenue_month
                and s.new_revenue_stream = 'Deel Shield Monthly Fee'
                and r.new_revenue_stream = 'Deel Shield Monthly Fee'
    group by all
),

revenue_flags as ( -- Lags the past revenues to identify if there was revenue generate for each contract in the past 3 months
    select
        revenue_month,
        contract_id,
        new_revenue_stream,
        revenue_in_usd,
        coalesce(revenue_in_usd > 0, false) as has_m0_revenue,
        coalesce(
            (
                sum(revenue_in_usd)
                    over (partition by contract_id, new_revenue_stream order by revenue_month asc rows between unbounded preceding and 1 preceding)
            )
            > 0,
            false
        ) as has_revenue_before,
        coalesce((lag(revenue_in_usd, 1) over (partition by new_revenue_stream, contract_id order by revenue_month asc)) > 0, false)
            as has_m1_revenue,
        coalesce((lag(revenue_in_usd, 2) over (partition by new_revenue_stream, contract_id order by revenue_month asc)) > 0, false)
            as has_m2_revenue,
        coalesce((lag(revenue_in_usd, 3) over (partition by new_revenue_stream, contract_id order by revenue_month asc)) > 0, false) as has_m3_revenue
    from consolidated
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['revenue_month', 'contract_id', 'new_revenue_stream']) }} as unique_key
from revenue_flags
