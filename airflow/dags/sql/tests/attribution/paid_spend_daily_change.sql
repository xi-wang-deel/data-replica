with stg_paid_campaign_day_aggr as (
    select day,
           channel,
           sum(amount_usd) as spend
    from transformation.dbt_attribution.stg_paid_campaign_day_aggr
    where
        day > current_date - interval '3 days'
    group by 1, 2
    order by 1 desc
),

lag_added as(
    select
        day,
        channel,
        spend,
        lag(spend,1) over (partition by channel order by day) as spend_yesterday,
        spend * 1.0 / nullif(lag(spend,1) over (partition by channel order by day),0) as diff
    from stg_paid_campaign_day_aggr
    where
        day > current_date - interval '3 days'
    order by 1 desc
)

select
    day,
    channel,
    spend,
    spend_yesterday,
    diff
from lag_added
where
    day = current_date - interval '1 days'
    and (diff > 3 or diff < 0.2)
