{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with stg_paid_campaign_day_aggr_country as (
    select
        day,
        country,
        channel,
        sum(spend) as ad_spend_usd
    from --analytics.dbt_marketing.paid_performance_with_countries
        {{ ref('paid_performance_with_countries') }}
    where campaign_group in ('acquisition', 'other')
    group by 1,2,3
),

attribution_whole_funnel as (
    select
        period,
        coalesce(country, 'not-available') as country,
        channel,
        category,
        sum(occurences) as occurences
    from --transformation.dbt_attribution.attribution_whole_funnel_countries
        {{ ref('attribution_whole_funnel_countries') }}
    where channel not in ('intercom', 'self_signup', 'event', 'webinar') --, 'partnerships')
    group by 1,2,3,4
),

other_only as (
    select
        period,
        country,
        category,
        coalesce(sum(occurences), 0) as total,
        coalesce(sum(case when channel = 'other' then occurences end), 0) as other_total
    from attribution_whole_funnel
    group by 1,2,3
),

other_split_logic_applied as (
    select
        a.period,
        a.country,
        a.channel,
        a.occurences as attributed,
        coalesce(o.other_total, 0) * (a.occurences * 1.0 / sum(a.occurences) over (partition by a.category, a.country, a.period)) as unattributed,
        (a.occurences + ((coalesce(o.other_total, 0)) * (a.occurences * 1.0 / sum(a.occurences) over (partition by a.category, a.country, a.period)))) as unattributed_and_attributed,
        a.category,
        coalesce(p.ad_spend_usd,0) as ad_spend,
        a.occurences * 1.0 / sum(a.occurences) over (partition by a.category, a.country, a.period) as share_chan_day,
        coalesce(o.total,0) as heap_total,
        coalesce(o.other_total,0) as other_total
    from
        attribution_whole_funnel a
        join other_only o
            on o.period = a.period
            and o.country = a.country
            and o.category = a.category
        left join stg_paid_campaign_day_aggr_country p
            on p.day = a.period
            and p.country = a.country
            and p.channel = a.channel
            and o.category = 'attribution_uniques'
    where a.channel != 'other'
)

select
    {{ dbt_utils.surrogate_key(['period', 'country', 'channel']) }} as pk,
    period,
    country,
    channel,
    sum(case when category = 'attribution_uniques' then round(unattributed_and_attributed,1) else 0 end) as attribution_uniques,
    sum(case when category = 'attribution_demo_booked' then round(unattributed_and_attributed,1) else 0 end) as attribution_demo_booked,
    sum(case when category = 'attribution_demo_completed' then round(unattributed_and_attributed,1) else 0 end) as attribution_demo_completed,
    sum(case when category = 'attribution_sqo' then round(unattributed_and_attributed,1) else 0 end) as attribution_sqo,
    sum(case when category = 'attribution_closed_won' then round(unattributed_and_attributed,1) else 0 end) as attribution_closed_won,
    sum(case when category = 'attribution_uniques' then ad_spend else 0 end) as ad_spend
from other_split_logic_applied
group by 1,2,3,4
order by 2 desc, 3