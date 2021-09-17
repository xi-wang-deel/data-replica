{{config(
    tags = ["revenue"]
)}}

select sum(case when organization_id is not null then revenue_in_usd end) / sum(revenue_in_usd) revenue_coverage
from {{ref('fact_revenues')}} fr
join {{ref('dim_revenue_stream')}} rs on rs.revenue_stream_id = fr.revenue_stream_id
where rs.revenue_type = 'Company'
having revenue_coverage <= 0.97
