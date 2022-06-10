/****************************************************************

Campaign channel rules.

Mostly spent $x amount without conversion and no conversion in last 7 days.
Include total spend and CPL (cost per lead) for last 30 days.

****************************************************************/

with last_30_days as (
    select
        channel,
        campaign,
        sum(spend) as total_spend_last_30_days,
        sum(demos_booked) as total_demos_last_30_days,
        sum(sqos) as total_sqos_last_30_days
    from analytics.dbt_marketing.paid_performance
    where day >= current_date - interval '30 day'
    group by 1,2
),

channel_rules as (
    -- Facebook, Linkedin
    select
        channel,
        campaign,
        'No conversion in >=7 days with $3500 spend' as rule
    from analytics.dbt_marketing.paid_performance
    where 
        campaign_group not in ('awareness', 'consideration')
        and channel in ('facebook_paid_ads', 'linkedin_paid_ads')
    -- Either passed day 7 and passes $3500
    qualify (lag(spend_since_latest_conversion) over (partition by channel, campaign order by day) < 3500
        and spend_since_latest_conversion >= 3500
        and day = current_date - interval '1 day'
        and days_since_latest_conversion > 7)
    -- or already passed $3500 and hits day 7
    or (lag(spend_since_latest_conversion) over (partition by channel, campaign order by day) < spend_since_latest_conversion
        and spend_since_latest_conversion >= 3500
        and day = current_date - interval '1 day'
        and days_since_latest_conversion = 7)

    union  -- don't keep duplicates

    -- Google
    select
        channel,
        campaign,
        'No conversion in >=7 days with $6000 spend' as rule
    from analytics.dbt_marketing.paid_performance
    where 
        campaign_group not in ('awareness', 'consideration')
        and channel in ('google_paid_ads')
    qualify (lag(spend_since_latest_conversion) over (partition by channel, campaign order by day) < 6000
        and spend_since_latest_conversion >= 6000
        and day = current_date - interval '1 day'
        and days_since_latest_conversion > 7)
    or (lag(spend_since_latest_conversion) over (partition by channel, campaign order by day) < spend_since_latest_conversion
        and spend_since_latest_conversion >= 6000
        and day = current_date - interval '1 day'
        and days_since_latest_conversion = 7)

    union  -- don't keep duplicates

    -- Not Facebook, Linkedin, Google
    select
        channel,
        campaign,
        'No conversion in >=7 days with $3000 spend' as rule
    from analytics.dbt_marketing.paid_performance
    where 
        campaign_group not in ('awareness', 'consideration')
        and channel not in ('facebook_paid_ads', 'linkedin_paid_ads', 'google_paid_ads')
    qualify (lag(spend_since_latest_conversion) over (partition by channel, campaign order by day) < 3000
        and spend_since_latest_conversion > 3000
        and day = current_date - interval '1 day'
        and days_since_latest_conversion > 7)
    or (lag(spend_since_latest_conversion) over (partition by channel, campaign order by day) < spend_since_latest_conversion
        and spend_since_latest_conversion >= 3000
        and day = current_date - interval '1 day'
        and days_since_latest_conversion = 7)

    union  -- don't keep duplicates
    
    -- $8000 CPL
    select
        channel,
        campaign,
        '$8000 CPL' as rule
    from analytics.dbt_marketing.paid_performance
    where 
        campaign_group not in ('awareness', 'consideration')
    qualify lag(cumulative_spend / iff(cumulative_demos_booked = 0, 1, cumulative_demos_booked)) over (partition by channel, campaign order by day) < 8000
        and cumulative_spend / iff(cumulative_demos_booked = 0, 1, cumulative_demos_booked) >= 8000
        and day = current_date - interval '1 day'
    
    union  -- don't keep duplicates

    -- $8000 spend with no leads
    select
        channel,
        campaign,
        '$8000 total spend with no leads' as rule
    from analytics.dbt_marketing.paid_performance
    where 
        campaign_group not in ('awareness', 'consideration')
    qualify lag(cumulative_spend) over (partition by channel, campaign order by day) < 8000
        and cumulative_spend >= 8000
        and cumulative_demos_booked = 0
        and day = current_date - interval '1 day'
)

select 
    ps.channel,
    ps.campaign,
    ps.rule,
    '$' || replace(to_varchar(ld.total_spend_last_30_days, '999,999,999,999.00'), ' ', '') as "Spend last 30 days",
    '$' || replace(to_varchar(ld.total_spend_last_30_days / nullif(ld.total_demos_last_30_days, 0), '999,999,999,999.00'), ' ', '') as "CPL last 30 days"
from channel_rules ps
left join last_30_days ld 
    on ps.channel = ld.channel
    and ps.campaign = ld.campaign
order by ld.total_spend_last_30_days desc
