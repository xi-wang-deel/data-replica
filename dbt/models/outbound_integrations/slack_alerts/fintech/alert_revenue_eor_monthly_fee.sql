-- alert_revenue_eor_monthly_fee.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with date_spine as (
    select distinct
        rev.new_revenue_stream,
        d.date
    from {{ ref('dim_date') }} as d
        cross join {{ ref('fact_revenues') }} as rev
    where
        d.date <= current_date()
        and rev.new_revenue_stream = 'EOR Monthly Fee'

),

revenue as (
    select
        ds.date,
        coalesce(sum(u.revenue_in_usd), 0) as revenue_in_usd,
        ds.new_revenue_stream
    from date_spine as ds
        left join {{ ref('fact_revenues') }} as u
            on
                ds.date = u.revenue_date::date
                and ds.new_revenue_stream = u.new_revenue_stream
    where day(u.revenue_date) = 24
    group by all
),

final as (
    select
        *,
        lag(revenue_in_usd) over (partition by new_revenue_stream order by date) as previous_day_amount
    from revenue
),

day_over_day as (
    select
        *,
        round(
            case
                when previous_day_amount = 0 or previous_day_amount is null then null
                else ((revenue_in_usd - previous_day_amount) / previous_day_amount)
            end, 2
        ) as day_over_day_pct
    from final
)

select *
from day_over_day
where
    abs(day_over_day_pct) > 0.5
    and date = current_date()
