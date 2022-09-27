/** 
Author: Ramazan Basaran

It fires days that have less than 10% lead to opportunity match rate. 
It is needed because Demo Converted and Demo Closed metrics on Looker are dependent to this match rate.
If metrics on Looker decreases, it alerts growth team.
**/

with daily_ratio as (
    select
        date_trunc(day, l.lead_created_date)::date as day,
        count(l.lead_id) as lead_count,
        count(case when o.opportunity_id is not null then l.lead_id end) as matched_lead,
        count(case when o.opportunity_id is not null then l.lead_id end) / nullif(count(l.lead_id), 0) as match_rate
    from transformation.dbt_salesforce.active_salesforce_leads l
    left join transformation.dbt_salesforce.active_salesforce_opportunities o
        on l.opportunity_id = o.opportunity_id
    where l.lead_created_date >= current_date - interval '21 days'
        and l.lead_created_date < current_date - interval '7 days'
    group by 1
)

select *
from daily_ratio
where match_rate < 0.1
order by 1 desc