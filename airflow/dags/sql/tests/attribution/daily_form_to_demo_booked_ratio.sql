/** 
Author: Ramazan Basaran

It fires days that have less than 20% form to demo ratio. 
It is needed because we mainly reports demo booked on Looker. 
If demo booked number decreases, it alerts growth team. 
**/

with daily_ratio as (
    select
        date_trunc(day, created_date)::date as day,
        count(id) as lead_count,
        count(case when first_demo_date_c is not null or is_converted = true then id end) as demo_count,
        count(case when first_demo_date_c is not null or is_converted = true then id end) / nullif(count(id), 0) as form_to_demo
    from raw.salesforce.lead
    where created_date >= current_date - interval '7 days'
    group by 1
)

select *
from daily_ratio
where form_to_demo < 0.2