{{config(
    tags = ["revenue"]
)}}

select sum(case when organization_id is not null then revenue_in_usd end) / sum(revenue_in_usd) revenue_coverage
from {{ref('fact_revenues')}}
having revenue_coverage <= 0.97
