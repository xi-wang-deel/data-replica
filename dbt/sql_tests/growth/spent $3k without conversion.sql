/****************************************************************

Spent $3k on campaign without conversion.
Include total spend and CPL (cost per lead) for last 30 days

****************************************************************/

with last_30_days as (
    select
        channel,
        campaign,
        sum(spend) as total_spend_last_30_days,
        sum(demos_booked) as total_demos_last_30_days
    from analytics.dbt_marketing.paid_performance
    where day >= current_date - interval '30 day'
    group by 1,2
),

past_3k_spend as (
    select
        channel,
        campaign
    from analytics.dbt_marketing.paid_performance
    where campaign_group not in ('awareness', 'consideration')
    qualify lag(spend_since_latest_conversion) over (partition by channel, campaign order by day) < 3000
        and spend_since_latest_conversion >= 3000
        and day = current_date - interval '1 day'
    order by 1,2
)

select 
    ps.channel,
    ps.campaign,
    '$' || replace(to_varchar(ld.total_spend_last_30_days, '999,999,999,999.00'), ' ', '') as "Spend last 30 days",
    '$' || replace(to_varchar(ld.total_spend_last_30_days / nullif(ld.total_demos_last_30_days, 0), '999,999,999,999.00'), ' ', '') as "CPL last 30 days"
from past_3k_spend ps
left join last_30_days ld 
    on ps.channel = ld.channel
    and ps.campaign = ld.campaign
order by ld.total_spend_last_30_days desc
