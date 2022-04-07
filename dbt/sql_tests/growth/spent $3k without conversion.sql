/****************************************************************

Spent $3k on campaign without conversion

****************************************************************/

select
    channel,
    campaign
from analytics.dbt_marketing.paid_performance
where campaign_group not in ('awareness', 'consideration')
qualify lag(spend_since_latest_conversion) over (partition by channel, campaign order by day) < 3000
    and spend_since_latest_conversion >= 3000
    and day = current_date - interval '1 day'
order by 1,2