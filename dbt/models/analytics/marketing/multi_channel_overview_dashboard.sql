{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with stg_paid_campaign_day_aggr as (
    select
        day,
        channel_group,
        channel,
        sum(spend) as ad_spend_usd
    from
        {{ ref('paid_performance') }}
    where campaign_group in ('acquisition', 'other')
    group by 1,2,3
),

attribution_whole_funnel as (
    select
        period,
        channel_group,
        channel,
        category,
        sum(occurences) as occurences
    from {{ ref('attribution_whole_funnel') }}
    group by 1,2,3,4
),

other_only as (
    select
        period,
        category,
        coalesce(sum(occurences),0) as total,
        coalesce(sum(case when channel = 'other' then occurences end),0) as other_total
    from attribution_whole_funnel
    group by 1,2
),

other_split_logic_applied as (
    select
        a.period,
        a.channel_group,
        a.channel,
        a.occurences as attributed,
        coalesce(o.other_total,0) * (a.occurences * 1.0 / sum(a.occurences) over (partition by a.category, a.period)) as unattributed,
        (a.occurences + ((coalesce(o.other_total,0)) * (a.occurences * 1.0 / sum(a.occurences) over (partition by a.category, a.period)))) as unattributed_and_attributed,
        a.category,
        coalesce(p.ad_spend_usd,0) as ad_spend,
        a.occurences * 1.0 / sum(a.occurences) over (partition by a.category, a.period) as share_chan_day,
        coalesce(o.total,0) as heap_total,
        coalesce(o.other_total,0) as other_total
    from
        attribution_whole_funnel as a
        join other_only as o
            on o.period = a.period
            and o.category = a.category
        left join stg_paid_campaign_day_aggr as p
            on p.day = a.period
            and p.channel = a.channel
            and o.category = 'attribution_uniques'
    where a.channel != 'other'
)

--pivot
select
    {{ dbt_utils.surrogate_key(['period', 'channel_group', 'channel']) }} as pk,
    period,
    channel_group,
    channel,
    sum(case when category = 'attribution_uniques' then unattributed_and_attributed else 0 end) as uniques,
    sum(case when category = 'attribution_demo_booked' then unattributed_and_attributed else 0 end) as demo_booked,
    sum(case when category = 'attribution_demo_completed' then unattributed_and_attributed else 0 end) as demo_completed,
    sum(case when category = 'attribution_converted_to_opp' then unattributed_and_attributed else 0 end) as converted_to_opp,
    sum(case when category = 'attribution_opp_closed_won' then unattributed_and_attributed else 0 end) as opp_closed_won,
    sum(case when category = 'attribution_uniques' then ad_spend else 0 end) as ad_spend
from other_split_logic_applied
group by 1,2,3,4
order by 2 desc, 3