/**
Author: Ramazan Basaran

Inform us if lead source is null leads are increasing
**/

with week_aggregations as (
    select
        date_trunc('week', created_date) as day,
        'week' as aggregation,
        count(id) as lead_count,
        lag(count(id), 1) over (order by date_trunc('week', created_date)) as lead_pre_period,
                count(id) * 1.0 /
                nullif(lag(count(id), 1) over (order by date_trunc('week', created_date)), 0) -1 as diff
    from raw.salesforce.lead
    where
        date_trunc('day', created_date) < current_date - interval '1 weeks'
        and lead_source is null
        and date_trunc('day', created_date) >= current_date - interval '6 weeks'
    group by 1
    order by 1 desc
)

select *
from week_aggregations
where diff > 0.75