{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with stg_paid_campaign_day_aggr as (
    select
        day,
        channel,
        sum(spend) as ad_spend_usd
    from
        {{ ref('paid_performance') }}
    where campaign_group in ('acquisition', 'other')
    group by 1, 2
    order by 1 desc
),

attribution_whole_funnel as (
    select
        period,
        channel,
        category,
        sum(occurences) as occurences
    from {{ ref('attribution_whole_funnel') }}
    where channel not in ('intercom', 'self_signup', 'event', 'webinar') --, 'partnerships')
    group by 1,2,3
    order by 1 desc,3,2,4 desc
),

other_only as (
    select
        period,
        category,
        coalesce(sum(occurences),0) as total,
        coalesce(sum(case when channel = 'other' then occurences end),0) as other_total
    from attribution_whole_funnel
    group by 1,2
    order by 1 desc
),

other_split_logic_applied as (
    select
        attribution_whole_funnel.period,
        attribution_whole_funnel.channel,
        attribution_whole_funnel.occurences as attributed,
        coalesce(other_only.other_total,0) * (attribution_whole_funnel.occurences * 1.0 / sum(attribution_whole_funnel.occurences) over (partition by attribution_whole_funnel.category, attribution_whole_funnel.period)) as unattributed,
        (attribution_whole_funnel.occurences + ((coalesce(other_only.other_total,0)) * (attribution_whole_funnel.occurences * 1.0 / sum(attribution_whole_funnel.occurences) over (partition by attribution_whole_funnel.category, attribution_whole_funnel.period)))) as unattributed_and_attributed,
        attribution_whole_funnel.category,
        coalesce(stg_paid_campaign_day_aggr.ad_spend_usd,0) as ad_spend,
        attribution_whole_funnel.occurences * 1.0 / sum(attribution_whole_funnel.occurences) over (partition by attribution_whole_funnel.category, attribution_whole_funnel.period) as share_chan_day,
        coalesce(other_only.total,0) as heap_total,
        coalesce(other_only.other_total,0) as other_total
    from
        attribution_whole_funnel
        join other_only
            on other_only.period = attribution_whole_funnel.period
            and other_only.category = attribution_whole_funnel.category
        left join stg_paid_campaign_day_aggr
            on stg_paid_campaign_day_aggr.day = attribution_whole_funnel.period
            and stg_paid_campaign_day_aggr.channel = attribution_whole_funnel.channel
            and other_only.category = 'attribution_uniques'
    where attribution_whole_funnel.channel != 'other'
)

--pivot
select
    {{ dbt_utils.surrogate_key(['period', 'channel']) }} as pk,
    period,
    channel,
    sum(case when category = 'attribution_uniques' then round(unattributed_and_attributed,1) else 0 end) as attribution_uniques,
    sum(case when category = 'attribution_demo_booked' then round(unattributed_and_attributed,1) else 0 end) as attribution_demo_booked,
    sum(case when category = 'attribution_demo_completed' then round(unattributed_and_attributed,1) else 0 end) as attribution_demo_completed,
    sum(case when category = 'attribution_sqo' then round(unattributed_and_attributed,1) else 0 end) as attribution_sqo,
    sum(case when category = 'attribution_closed_won' then round(unattributed_and_attributed,1) else 0 end) as attribution_closed_won,
    sum(case when category = 'attribution_uniques' then ad_spend else 0 end) as ad_spend
from other_split_logic_applied
group by 1,2,3
order by 2 desc, 3