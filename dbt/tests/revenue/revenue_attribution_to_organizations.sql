{{config(
    tags = ["revenue"],
    enabled = false
)}}

select sum(case when fr.organization_id is not null then fr.revenue_in_usd end) / sum(fr.revenue_in_usd) as revenue_coverage
from {{ ref('fact_revenues') }} fr
having revenue_coverage <= 0.97
