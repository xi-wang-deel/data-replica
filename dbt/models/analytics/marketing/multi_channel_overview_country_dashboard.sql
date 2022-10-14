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
        sum(impressions) as impressions,
        sum(clicks) as clicks,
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
    where category != 'attribution_revenue'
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
        a.occurences * 1.0 / sum(a.occurences) over (partition by a.category, a.country, a.period) as share_chan_day,
        coalesce(o.total,0) as heap_total,
        coalesce(o.other_total,0) as other_total
    from
        attribution_whole_funnel a
        join other_only o
            on o.period = a.period
            and o.country = a.country
            and o.category = a.category
    where a.channel != 'other'
),

other_only_countries as (
    select
        period,
        country,
        category,
        sum(total) as total
    from other_only
    where total = other_total
    group by 1,2,3
),

monthly_chan_share_base as (
    select
        date_trunc(month, period) as month,
        country,
        channel,
        category,
        sum(unattributed_and_attributed) as unattributed_and_attributed
    from other_split_logic_applied
    group by 1,2,3,4
),

monthly_chan_share as (
    select
        month,
        country,
        channel,
        category,
        unattributed_and_attributed,
        sum(unattributed_and_attributed) over (partition by month, country, category) as total_attributed,
        (unattributed_and_attributed * 1.0 / sum(unattributed_and_attributed) over (partition by month, country, category)) as chan_share
    from monthly_chan_share_base
),

other_only_attributed as (
    select
        oc.period,
        oc.country,
        mcs.channel,
        oc.category,
        mcs.chan_share,
        sum(oc.total) * mcs.chan_share as attributed
    from other_only_countries oc
    left join monthly_chan_share mcs
        on date_trunc(month, oc.period) = mcs.month
        and oc.country = mcs.country
        and oc.category = mcs.category
    group by 1,2,3,4,5
),

unioned as (
    select
        period,
        country,
        channel,
        category,
        sum(unattributed_and_attributed) as unattributed_and_attributed,
        null as ad_spend,
        null as impressions,
        null as clicks
    from other_split_logic_applied
    group by 1,2,3,4
    union
    select
        period,
        country,
        channel,
        category,
        sum(attributed) as unattributed_and_attributed,
        null as ad_spend,
        null as impressions,
        null as clicks
    from other_only_attributed
    group by 1,2,3,4
    union
    select
        day as period,
        country,
        channel,
        'platform_data' as category,
        null as unattributed_and_attributed,
        sum(ad_spend_usd) as ad_spend,
        sum(impressions) as impressions,
        sum(clicks) as clicks
    from stg_paid_campaign_day_aggr_country
    group by 1,2,3
),

final_metrics as (
    select
        u.period,
        dc.deel_region as region,
        rt.region_tier as tier,
        u.country,
        u.channel,
        sum(case when u.category = 'attribution_uniques' then round(u.unattributed_and_attributed, 1) else 0 end) as uniques,
        sum(case when u.category = 'attribution_demo_form_submitted' then round(u.unattributed_and_attributed, 1) else 0 end) as demo_form_submitted,
        sum(case when u.category = 'attribution_demo_booked' then round(u.unattributed_and_attributed, 1) else 0 end) as demo_booked,
        sum(case when u.category = 'attribution_demo_completed' then round(u.unattributed_and_attributed, 1) else 0 end) as demo_completed,
        sum(case when u.category = 'attribution_demo_converted' then round(u.unattributed_and_attributed, 1) else 0 end) as demo_converted,
        sum(case when u.category = 'attribution_demo_closed' then round(u.unattributed_and_attributed, 1) else 0 end) as demo_closed,
        sum(case when u.category = 'platform_data' then u.ad_spend else 0 end) as ad_spend,
        sum(case when u.category = 'platform_data' then u.impressions else 0 end) as impressions,
        sum(case when u.category = 'platform_data' then u.clicks else 0 end) as clicks
    from unioned u
    left join --analytics.dbt.dim_country as dc
        {{ ref('dim_country') }} as dc
        on u.country = dc.name
    left join --raw.google_sheets.dim_region_tiers rt
        {{ source('google_sheets','dim_region_tiers') }} as rt
        on dc.name = rt.country_name
        and dc.deel_region = rt.deel_region
    group by 1,2,3,4,5
),

expected_rate_calculation_channel_base as (
    select
        date_trunc(month, period) as period_month,
        region,
        country,
        channel,
        sum(demo_converted) as converted_sum,
        sum(demo_closed) as closed_sum
    from final_metrics
    group by 1,2,3,4
),

expected_rate_calculation_channel as (
    select
        period_month,
        region,
        country,
        channel,
        converted_sum,
        closed_sum,
        --country
        sum(converted_sum) over (partition by country, channel order by period_month rows between 9 preceding and 4 preceding) as converted_base_country,
        sum(closed_sum) over (partition by country, channel order by period_month rows between 9 preceding and 4 preceding) as closed_won_base_country,
        iff(sum(converted_sum) over (partition by country, channel order by period_month rows between 9 preceding and 4 preceding) > 0,
            sum(closed_sum) over (partition by country, channel order by period_month rows between 9 preceding and 4 preceding) * 1.0 /
                sum(converted_sum) over (partition by country, channel order by period_month rows between 9 preceding and 4 preceding), 0) as conv_closed_ratio_country,
        --region
        sum(converted_sum) over (partition by region, channel order by period_month rows between 9 preceding and 4 preceding) as converted_base_region,
        sum(closed_sum) over (partition by region, channel order by period_month rows between 9 preceding and 4 preceding) as closed_won_base_region,
        iff(sum(converted_sum) over (partition by region, channel order by period_month rows between 9 preceding and 4 preceding) > 0,
            sum(closed_sum) over (partition by region, channel order by period_month rows between 9 preceding and 4 preceding) * 1.0 /
                sum(converted_sum) over (partition by region, channel order by period_month rows between 9 preceding and 4 preceding), 0) as conv_closed_ratio_region
    from expected_rate_calculation_channel_base
)

select
    {{ dbt_utils.surrogate_key(['f.period', 'f.country', 'f.channel']) }} as pk,
    f.period,
    f.region,
    f.tier,
    f.country,
    f.channel,
    e.conv_closed_ratio_country,
    e.conv_closed_ratio_region,
    e.converted_base_country,
    e.closed_won_base_country,
    e.converted_base_region,
    e.closed_won_base_region,
    sum(f.uniques) as uniques,
    sum(f.demo_form_submitted) as demo_form_submitted,
    sum(f.demo_booked) as demo_booked,
    sum(f.demo_completed) as demo_completed,
    sum(f.demo_converted) as demo_converted,
    ceil(sum(f.demo_converted) * e.conv_closed_ratio_country, 1) as expected_demo_closed_country,
    ceil(sum(f.demo_converted) * e.conv_closed_ratio_region, 1) as expected_demo_closed_region,
    sum(f.demo_closed) as demo_closed,
    sum(f.ad_spend) as ad_spend,
    sum(f.impressions) as impressions,
    sum(f.clicks) as clicks
from final_metrics f
left join expected_rate_calculation_channel e
    on e.period_month = date_trunc(month, f.period)
    and e.country = f.country
    and e.channel = f.channel
group by 1,2,3,4,5,6,7,8,9,10,11,12