/****************************************************************

Spent $3k on campaign without conversion

****************************************************************/

select
    day
    channel,
    campaign,
    campaign_status,
    campaign_group,
    campaign_type,
    campaign_region,
    round(spend_since_latest_conversion, 2) as spend_since_latest_conversion,
    days_since_latest_conversion
from analytics.dbt_marketing.paid_performance
qualify lag(spend_since_latest_conversion) over (partition by channel, campaign order by day) < 3000
    and spend_since_latest_conversion >= 3000
    and day = current_date - interval '1 day'