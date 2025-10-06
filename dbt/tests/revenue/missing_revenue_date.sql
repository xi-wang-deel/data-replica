{{config(
    tags = ["revenue"]
)}}

select count(*) as count_revenues_without_date
from {{ ref('fact_revenues_base') }} fr
where fr.revenue_date is null
having count_revenues_without_date > 0