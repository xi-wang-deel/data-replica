/** 
Author: Ramazan Basaran

It fires days/lead sources that have increase more than 75% or decrease more than 50%. 
It is needed to have insights about how source data is changing. 
If there is huge increase or decrease, we can inform growth team proactively. 
**/

with day_aggregations as (
    select
        date_trunc('day', created_date) as day,
        lead_source,
        count(id) as lead_count,
        lag(count(id), 1) over (partition by lead_source order by date_trunc('day', created_date)) as lead_yesterday,
                count(id) * 1.0 /
                nullif(lag(count(id), 1) over (partition by lead_source order by date_trunc('day', created_date)), 0) -1 as diff
    from raw.salesforce.lead
    where date_trunc('day', created_date) < current_date
        and date_trunc('day', created_date) >= current_date - interval '5 days'
        and lead_source ilike 'Inbound%'
    group by 1,2
)

select *
from day_aggregations
where lead_source not in ('Inbound-Event', 'Inbound-Partnerships', 'Inbound-Roots-Website')
    and lead_count > 4
    and lead_yesterday > 4
    and (diff > 1 or diff < -0.8)