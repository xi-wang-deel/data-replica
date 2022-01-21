/****************************************************************

Get dates a revenue streams that have no revenue for more than 
X days. Depending on the rev_stream, we could spect to have more
than three consecutive days without revenue.

****************************************************************/

with stream_dates as (
    select
        s.revenue_stream_id,
        d.date,
        s.revenue_category,
        case s.revenue_category
            when 'EOR' then 6
            when 'Equipment' then 4
            else 2
        end as validate_days
    from
        analytics.dbt_revenue.dim_revenue_stream s
        cross join transformation.dbt.dim_date d
    where
        d.date <= current_date
        and d.date >= '2021-10-01'; -- (select min(revenue_date) from analytics.dbt_revenue.fact_revenues_base b where b.revenue_stream_id = s.revenue_stream_id)
)

select
    d.date,
    d.revenue_stream_id,
    d.revenue_category,
    d.validate_days
from
    stream_dates d
    left join analytics.dbt_revenue.fact_revenues r
        on d.revenue_stream_id = r.revenue_stream_id
        and d.date = r.revenue_date
group by
    1, 2, 3, 4
having (select sum(revenue_in_usd) from analytics.dbt_revenue.fact_revenues i where i.revenue_date between d.date and dateadd(d, d.validate_days, d.date) and i.revenue_stream_id = d.revenue_stream_id) = 0
order by 1 desc;