{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"],
    enabled = False
) }}

with final_heap_model as (
    select
        period as day,
        channel_group,
        channel,
        coalesce(campaign, 'campaign_not_available') as campaign,
        sum(case when category = 'attribution_uniques' then occurences else 0 end) as attribution_uniques,
        sum(case when category = 'attribution_object_created' then occurences else 0 end) as attribution_object_created,
        sum(case when category = 'attribution_demo_booked' then occurences else 0 end) as attribution_demo_booked,
        sum(case when category = 'attribution_demo_booked' and has_hr_demo then occurences else 0 end) as attribution_hr_demo_booked,
        sum(case when category = 'attribution_demo_completed' then occurences else 0 end) as attribution_demo_completed,
        sum(case when category = 'attribution_converted_to_opp' then occurences else 0 end) as attribution_converted_to_opp,
        sum(case when category = 'attribution_converted_to_opp' and has_hr_demo then occurences else 0 end
        ) as attribution_hr_demo_converted_to_opp,
        sum(case when category = 'attribution_opp_closed_won' then occurences else 0 end) as attribution_opp_closed_won
    from {{ ref('attribution_whole_funnel') }}
    where
        period >= '2021-06-01'
        and channel_group not in ('other', 'nonpaid', 'internal_deel_testing', 'organic')
    group by 1, 2, 3, 4
),

all_platform_data_channels as (
    select
        day,
        channel_group,
        channel,
        coalesce(campaign_name, 'campaign_not_available') as campaign,
        sum(impressions) as impressions,
        sum(clicks) as clicks,
        sum(engagements) as engagements,
        sum(conversions) as conversions,
        sum(amount_usd) as amount_usd
    from --transformation.dbt_attribution.stg_paid_campaign_day_aggr
        {{ ref('stg_paid_campaign_day_aggr') }}
    where day >= '2021-06-01'
    group by 1, 2, 3, 4
),

resources_downloaded as (
    select
        date_trunc(day, submitted_at)::date as day,
        channel_group,
        channel,
        campaign,
        sum(resource_downloaded) as resources_downloaded
    from --analytics.dbt_marketing.resource_downloads_attribution
        {{ ref('resource_downloads_attribution') }}
    group by 1, 2, 3, 4
),

final_table_base as (
    select
        coalesce(a.day, fhm.day, dr.day)::date as day,
        coalesce(a.channel_group, fhm.channel_group, dr.channel_group) as channel_group,
        coalesce(a.channel, fhm.channel, dr.channel) as channel,
        coalesce(a.campaign, fhm.campaign, dr.campaign, 'campaign_not_available') as campaign,
        coalesce(a.clicks, 0) as clicks,
        coalesce(a.impressions, 0) as impressions,
        coalesce(a.engagements, 0) as engagements,
        coalesce(a.conversions, 0) as conversions,
        coalesce(a.amount_usd, 0) as spend,
        coalesce(fhm.attribution_uniques, 0) as uniques,
        coalesce(fhm.attribution_object_created, 0) as object_created,
        coalesce(fhm.attribution_demo_booked, 0) as demo_booked,
        coalesce(fhm.attribution_hr_demo_booked, 0) as hr_demo_booked,
        coalesce(fhm.attribution_demo_completed, 0) as demo_completed,
        coalesce(fhm.attribution_converted_to_opp, 0) as converted_to_opp,
        coalesce(fhm.attribution_hr_demo_converted_to_opp, 0) as hr_demo_converted_to_opp,
        coalesce(fhm.attribution_opp_closed_won, 0) as opp_closed_won,
        coalesce(dr.resources_downloaded, 0) as resources_downloaded
    from
        final_heap_model as fhm
        full outer join all_platform_data_channels as a
            on
                fhm.day::date = a.day::date
                and fhm.channel_group = a.channel_group
                and fhm.channel = a.channel
                and fhm.campaign = a.campaign
        left join resources_downloaded as dr
            on
                coalesce(a.day, fhm.day)::date = dr.day
                and coalesce(a.channel_group, fhm.channel_group) = dr.channel_group
                and coalesce(a.channel, fhm.channel) = dr.channel
                and coalesce(a.campaign, fhm.campaign, 'campaign_not_available') = dr.campaign
),

first_day_of_campaign as (
    select
        channel,
        campaign,
        min(day) as first_day
    from final_table_base
    group by 1, 2
),

last_day_with_spend as (
    select
        campaign,
        channel,
        max(day) as last_paid_day
    from final_table_base
    where spend != 0
    group by 1, 2
),

last_day_with_conversion as (
    select
        channel,
        campaign,
        max(day) as last_conversion_day
    from final_table_base
    where demo_booked > 0
    group by 1, 2
),

final_table as (
    select
        f.day,
        f.channel_group,
        f.channel,
        f.campaign,
        case
            when ldws.last_paid_day < current_date - 4
                then 'Inactive'
            when ldws.last_paid_day >= current_date - 4
                then 'Running'
            else 'No Spend'
        end as campaign_status,
        datediff('day', fdoc.first_day, f.day) as day_of_campaign,
        max(day_of_campaign) over (partition by f.channel, f.campaign) as latest_day_of_campaign,
        f.clicks,
        f.impressions,
        f.engagements,
        f.conversions,
        f.spend,
        sum(f.spend) over (partition by f.channel, f.campaign order by f.day asc rows unbounded preceding) as cumulative_spend,
        f.uniques,
        f.object_created,
        f.demo_booked,
        f.hr_demo_booked,
        sum(f.demo_booked) over (partition by f.channel, f.campaign order by f.day asc rows unbounded preceding) as cumulative_demo_booked,
        f.demo_completed,
        f.converted_to_opp,
        f.hr_demo_converted_to_opp,
        sum(f.converted_to_opp) over (partition by f.channel, f.campaign order by f.day asc rows unbounded preceding) as cumulative_converted_to_opp,
        f.opp_closed_won,
        f.resources_downloaded,
        cumulative_spend
        - sum(case when f.day <= coalesce(ldwc.last_conversion_day, fdoc.first_day) then f.spend else 0 end)
            over (partition by f.channel, f.campaign order by f.day asc rows unbounded preceding) as spend_since_latest_conversion,
        -- in some cases there is high spend because it's a main campaign but slight heap data lag
        -- so also require some time frame of high spend
        greatest(0, datediff('day', coalesce(ldwc.last_conversion_day, fdoc.first_day), f.day)) as days_since_latest_conversion,
        -- null if no spend, 0 if in the past, positive if after latest spend
        greatest(0, datediff('day', ldws.last_paid_day, f.day)) as days_since_latest_spend
    from
        final_table_base as f
        left join last_day_with_spend as ldws
            on
                f.campaign = ldws.campaign
                and f.channel = ldws.channel
        left join first_day_of_campaign as fdoc
            on
                f.channel = fdoc.channel
                and f.campaign = fdoc.campaign
        left join last_day_with_conversion as ldwc
            on
                f.channel = ldwc.channel
                and f.campaign = ldwc.campaign
)

select
    {{ dbt_utils.generate_surrogate_key(['f.day', 'f.channel_group', 'f.channel', 'f.campaign']) }} as pk,
    f.day,
    f.channel_group,
    f.channel,
    f.campaign,
    coalesce(dc.campaign_type, 'not-matched') as campaign_type,
    coalesce(dc.campaign_group, 'not-matched') as campaign_group,
    coalesce(dc.ad_type, 'not-matched') as ad_type,
    coalesce(dc.campaign_region, 'not-matched') as campaign_region,
    concat(dc.campaign_region, '-', dc.campaign_tier) as tier,
    f.campaign_status,
    f.day_of_campaign,
    f.latest_day_of_campaign,
    f.spend_since_latest_conversion,
    f.days_since_latest_conversion,
    f.days_since_latest_spend,
    sum(f.clicks) as clicks,
    sum(f.impressions) as impressions,
    sum(f.engagements) as engagements,
    sum(f.conversions) as conversions,
    sum(f.spend) as spend,
    sum(case when dc.campaign_group = 'acquisition' then f.spend end) as spend_acq,
    sum(f.cumulative_spend) as cumulative_spend,
    sum(f.uniques) as uniques,
    sum(f.object_created) as object_created,
    sum(f.demo_booked) as demo_booked,
    sum(f.hr_demo_booked) as hr_demo_booked,
    sum(f.cumulative_demo_booked) as cumulative_demo_booked,
    sum(f.demo_completed) as demo_completed,
    sum(f.converted_to_opp) as converted_to_opp,
    sum(f.hr_demo_converted_to_opp) as hr_demo_converted_to_opp,
    sum(f.cumulative_converted_to_opp) as cumulative_converted_to_opp,
    sum(f.opp_closed_won) as opp_closed_won,
    sum(f.resources_downloaded) as resources_downloaded
from final_table as f
    left join --analytics.dbt_marketing.dim_campaign dc
        {{ ref('dim_campaign') }} as dc
        on
            dc.campaign_name = f.campaign
            and dc.channel_group = f.channel_group
            and dc.channel = f.channel
group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16
