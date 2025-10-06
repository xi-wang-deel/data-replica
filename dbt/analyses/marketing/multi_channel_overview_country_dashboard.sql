{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"],
    enabled = False
) }}

with stg_paid_campaign_day_aggr_country as (
    select
        day,
        campaign_region as region,
        country,
        channel_group,
        channel,
        sum(impressions) as impressions,
        sum(clicks) as clicks,
        sum(spend) as ad_spend_usd
    from --analytics.dbt_marketing.paid_performance_with_countries
        {{ ref('paid_performance_with_countries') }}
    where campaign_group in ('acquisition', 'other')
    group by 1, 2, 3, 4, 5
),

attribution_whole_funnel as (
    select
        period,
        coalesce(country, 'not-available') as country,
        channel_group,
        channel,
        category,
        sum(occurences) as occurences
    from --transformation.dbt_attribution.attribution_whole_funnel_countries
        {{ ref('attribution_whole_funnel_countries') }}
    where
        category in (
            'attribution_uniques',
            'attribution_object_created',
            'attribution_demo_booked',
            'attribution_demo_completed',
            'attribution_converted_to_opp',
            'attribution_opp_closed_won'
        )
        or (category = 'attribution_revenue' and occurences > 0)
    group by 1, 2, 3, 4, 5
),

--applying country and channel level other allocation logic
other_only as (
    select
        period,
        country,
        category,
        coalesce(sum(occurences), 0) as total,
        coalesce(sum(case when channel = 'other' then occurences end), 0) as other_total
    from attribution_whole_funnel
    group by 1, 2, 3
),

other_split_logic_applied as (
    select
        a.period,
        a.country,
        a.channel_group,
        a.channel,
        a.occurences as attributed,
        coalesce(o.other_total, 0) * (a.occurences * 1.0 / sum(a.occurences) over (partition by a.category, a.country, a.period)) as unattributed,
        (
            a.occurences
            + ((coalesce(o.other_total, 0)) * (a.occurences * 1.0 / sum(a.occurences) over (partition by a.category, a.country, a.period)))
        ) as unattributed_and_attributed,
        a.category,
        a.occurences * 1.0 / sum(a.occurences) over (partition by a.category, a.country, a.period) as share_chan_day,
        coalesce(o.total, 0) as heap_total,
        coalesce(o.other_total, 0) as other_total
    from
        attribution_whole_funnel as a
        inner join other_only as o
            on
                a.period = o.period
                and a.country = o.country
                and a.category = o.category
    where a.channel != 'other'
),

other_only_countries as (
    select
        oo.period,
        coalesce(dc.deel_region, 'NAM') as region,
        oo.country,
        oo.category,
        sum(oo.total) as total
    from other_only as oo
        left join --analytics.dbt.dim_country dc
            {{ ref('dim_country') }} as dc
            on oo.country = dc.name
    where oo.total = oo.other_total
    group by 1, 2, 3, 4
),

monthly_chan_share_base_region as (
    select
        date_trunc(month, osla.period) as month,
        dc.deel_region as region,
        osla.channel_group,
        osla.channel,
        osla.category,
        sum(osla.unattributed_and_attributed) as unattributed_and_attributed
    from other_split_logic_applied as osla
        left join --analytics.dbt.dim_country dc
            {{ ref('dim_country') }} as dc
            on osla.country = dc.name
    group by 1, 2, 3, 4, 5
),

monthly_chan_share_region as (
    select
        month,
        region,
        channel_group,
        channel,
        category,
        unattributed_and_attributed,
        sum(unattributed_and_attributed) over (partition by month, region, category) as total_attributed,
        (unattributed_and_attributed * 1.0 / sum(unattributed_and_attributed) over (partition by month, region, category)) as chan_share
    from monthly_chan_share_base_region
),

other_only_attributed as (
    select
        oc.period,
        oc.country,
        oc.region,
        mcs.channel_group,
        mcs.channel,
        oc.category,
        mcs.chan_share,
        sum(oc.total) * mcs.chan_share as attributed
    from other_only_countries as oc
        left join monthly_chan_share_region as mcs
            on
                date_trunc(month, oc.period) = mcs.month
                and oc.region = mcs.region
                and oc.category = mcs.category
    group by 1, 2, 3, 4, 5, 6, 7
),

unioned as (
    select
        period,
        null as region,
        country,
        channel_group,
        channel,
        category,
        sum(unattributed_and_attributed) as unattributed_and_attributed,
        null as ad_spend,
        null as impressions,
        null as clicks
    from other_split_logic_applied
    group by 1, 2, 3, 4, 5, 6
    union
    select
        period,
        region,
        country,
        channel_group,
        channel,
        category,
        sum(attributed) as unattributed_and_attributed,
        null as ad_spend,
        null as impressions,
        null as clicks
    from other_only_attributed
    group by 1, 2, 3, 4, 5, 6
    union
    select
        day as period,
        region,
        country,
        channel_group,
        channel,
        'platform_data' as category,
        null as unattributed_and_attributed,
        sum(ad_spend_usd) as ad_spend,
        sum(impressions) as impressions,
        sum(clicks) as clicks
    from stg_paid_campaign_day_aggr_country
    group by 1, 2, 3, 4, 5
),

final_metrics as (
    select
        u.period,
        coalesce(u.region, dc.deel_region) as region,
        rt.region_tier as tier,
        case
            when rt.region_tier in ('EMEA-T1a', 'EMEA-T1b') then 'EMEA-T1'
            when rt.region_tier in ('Africa-T1', 'Africa-T2') then 'Africa'
            else rt.region_tier
        end as tier_group,
        u.country,
        u.channel_group,
        u.channel,
        sum(case when u.category = 'attribution_uniques' then u.unattributed_and_attributed else 0 end) as uniques,
        sum(case when u.category = 'attribution_object_created' then u.unattributed_and_attributed else 0 end) as object_created,
        sum(case when u.category = 'attribution_demo_booked' then u.unattributed_and_attributed else 0 end) as demo_booked,
        sum(case when u.category = 'attribution_demo_completed' then u.unattributed_and_attributed else 0 end) as demo_completed,
        sum(case when u.category = 'attribution_converted_to_opp' then u.unattributed_and_attributed else 0 end) as converted_to_opp,
        sum(case when u.category = 'attribution_opp_closed_won' then u.unattributed_and_attributed else 0 end) as opp_closed_won,
        sum(case when u.category = 'attribution_revenue' then u.unattributed_and_attributed else 0 end) as revenue,
        sum(case when u.category = 'platform_data' then u.ad_spend else 0 end) as ad_spend,
        sum(case when u.category = 'platform_data' then u.impressions else 0 end) as impressions,
        sum(case when u.category = 'platform_data' then u.clicks else 0 end) as clicks
    from unioned as u
        left join --analytics.dbt.dim_country as dc
            {{ ref('dim_country') }} as dc
            on u.country = dc.name
        left join --raw.google_sheets.dim_region_tiers rt
            {{ source('google_sheets_inhouse_ingestion','dim_region_tiers') }} as rt
            on
                dc.name = rt.country_name
                and dc.deel_region = rt.deel_region
    group by 1, 2, 3, 4, 5, 6, 7
),

--calculating expected closed/converted rate for each channel
expected_rate_calculation_base as (
    select distinct
        channel,
        tier_group
    from final_metrics
    where
        period between dateadd(month, -9, current_date) and dateadd(month, -3, current_date)
        and channel is not null
        and tier_group is not null
),

expected_rate_calculation_tier as (
    select
        b.tier_group,
        b.channel,
        sum(f.demo_booked) as demo_booked_base_tier,
        sum(f.converted_to_opp) as converted_to_opp_base_tier,
        sum(f.opp_closed_won) as opp_closed_won_base_tier
    from expected_rate_calculation_base as b
        left join final_metrics as f
            on
                b.tier_group = f.tier_group
                and b.channel = f.channel
                and f.period between dateadd(month, -9, current_date) and dateadd(month, -3, current_date)
    group by 1, 2
),

--fetching revenue per organization of last month for each channel
last_month_revenue_per_org_base as (
    select
        org.organization_id,
        case
            when rt.region_tier in ('EMEA-T1a', 'EMEA-T1b') then 'EMEA-T1'
            when rt.region_tier in ('Africa-T1', 'Africa-T2') then 'Africa'
            else rt.region_tier
        end as tier_group,
        concat(org.marketing_channel_first, '-', org.marketing_channel_last) as channel,
        sum(fr.revenue_in_usd) as total_rev
    from --analytics.dbt_revenue.fact_revenues fr
        {{ ref('fact_revenues') }} as fr
        inner join --analytics.dbt_postgres_rds.dim_organization org
            {{ ref('dim_organization') }} as org
            on fr.organization_id = org.organization_id
        left join --analytics.dbt.dim_country dc
            {{ ref('dim_country') }} as dc
            on org.legal_entity_country_code = dc.alpha_2
        left join --raw.google_sheets.dim_region_tiers rt
            {{ source('google_sheets_inhouse_ingestion','dim_region_tiers') }} as rt
            on
                dc.name = rt.country_name
                and dc.deel_region = rt.deel_region
    where
        date_trunc(month, fr.revenue_date)::date = dateadd(month, -1, date_trunc(month, current_date))
        and (org.sf_stage != 'Onboarding' or org.sf_stage is null) --onboarding excluded
    group by 1, 2, 3
),

last_month_revenue_per_org_marketing as (
    select
        tier_group,
        --total
        round(sum(total_rev)) as total_rev,
        count(distinct case when total_rev > 0 then organization_id end) as total_paid_org,
        sum(total_rev) / count(distinct case when total_rev > 0 then organization_id end) as rev_per_org,
        --facebook
        round(sum(case when channel ilike '%facebook_paid_ads%' then total_rev end)) as fb_touched_rev,
        count(distinct case when total_rev > 0 and channel ilike '%facebook_paid_ads%' then organization_id end) as total_paid_fb_org,
        sum(case when channel ilike '%facebook_paid_ads%' then total_rev end)
        / count(distinct case when total_rev > 0 and channel ilike '%facebook_paid_ads%' then organization_id end) as rev_per_fb_org,
        --google
        round(sum(case when channel ilike '%google_paid_ads%' then total_rev end)) as google_touched_rev,
        count(distinct case when total_rev > 0 and channel ilike '%google_paid_ads%' then organization_id end) as total_paid_google_org,
        sum(case when channel ilike '%google_paid_ads%' then total_rev end)
        / count(distinct case when total_rev > 0 and channel ilike '%google_paid_ads%' then organization_id end) as rev_per_google_org,
        --linkedin
        round(sum(case when channel ilike '%linkedin_paid_ads%' then total_rev end)) as li_touched_rev,
        count(distinct case when total_rev > 0 and channel ilike '%linkedin_paid_ads%' then organization_id end) as total_paid_li_org,
        sum(case when channel ilike '%linkedin_paid_ads%' then total_rev end)
        / count(distinct case when total_rev > 0 and channel ilike '%linkedin_paid_ads%' then organization_id end) as rev_per_li_org,
        --bing
        round(sum(case when channel ilike '%bing_paid_ads%' then total_rev end)) as bing_touched_rev,
        count(distinct case when total_rev > 0 and channel ilike '%bing_paid_ads%' then organization_id end) as total_paid_bing_org,
        sum(case when channel ilike '%bing_paid_ads%' then total_rev end)
        / count(distinct case when total_rev > 0 and channel ilike '%bing_paid_ads%' then organization_id end) as rev_per_bing_org,
        --twitter
        round(sum(case when channel ilike '%twitter_paid_ads%' then total_rev end)) as tw_touched_rev,
        count(distinct case when total_rev > 0 and channel ilike '%twitter_paid_ads%' then organization_id end) as total_paid_tw_org,
        sum(case when channel ilike '%twitter_paid_ads%' then total_rev end)
        / count(distinct case when total_rev > 0 and channel ilike '%twitter_paid_ads%' then organization_id end) as rev_per_tw_org
    from last_month_revenue_per_org_base
    group by 1
),

last_month_revenue_per_org as (
    select
        tier_group,
        'facebook_paid_ads' as channel,
        sum(fb_touched_rev) as total_rev,
        sum(total_paid_fb_org) as total_paid_org,
        sum(rev_per_fb_org) as revenue_per_org
    from last_month_revenue_per_org_marketing
    group by 1
    union
    select
        tier_group,
        'google_paid_ads' as channel,
        sum(google_touched_rev) as total_rev,
        sum(total_paid_google_org) as total_paid_org,
        sum(rev_per_google_org) as revenue_per_org
    from last_month_revenue_per_org_marketing
    group by 1
    union
    select
        tier_group,
        'linkedin_paid_ads' as channel,
        sum(li_touched_rev) as total_rev,
        sum(total_paid_li_org) as total_paid_org,
        sum(rev_per_li_org) as revenue_per_org
    from last_month_revenue_per_org_marketing
    group by 1
    union
    select
        tier_group,
        'bing_paid_ads' as channel,
        sum(bing_touched_rev) as total_rev,
        sum(total_paid_bing_org) as total_paid_org,
        sum(rev_per_bing_org) as revenue_per_org
    from last_month_revenue_per_org_marketing
    group by 1
    union
    select
        tier_group,
        'twitter_paid_ads' as channel,
        sum(tw_touched_rev) as total_rev,
        sum(total_paid_tw_org) as total_paid_org,
        sum(rev_per_tw_org) as revenue_per_org
    from last_month_revenue_per_org_marketing
    group by 1
)

select
    {{ dbt_utils.generate_surrogate_key(['f.period', 'f.country', 'f.channel']) }} as pk,
    f.period,
    f.region,
    f.tier,
    f.tier_group,
    f.country,
    f.channel_group,
    f.channel,
    --base metrics
    sum(f.uniques) as uniques,
    sum(f.object_created) as object_created,
    sum(f.demo_booked) as demo_booked,
    sum(f.demo_completed) as demo_completed,
    sum(f.converted_to_opp) as converted_to_opp,
    sum(f.opp_closed_won) as opp_closed_won,
    sum(f.revenue) as revenue,
    sum(f.ad_spend) as ad_spend,
    sum(f.impressions) as impressions,
    sum(f.clicks) as clicks,
    --expected ratio metrics
    iff(sum(e.converted_to_opp_base_tier) >= 20, sum(e.demo_booked_base_tier), null) as demo_booked_base_tier,
    iff(sum(e.converted_to_opp_base_tier) >= 20, sum(e.converted_to_opp_base_tier), null) as converted_to_opp_base_tier,
    iff(sum(e.converted_to_opp_base_tier) >= 20, sum(e.opp_closed_won_base_tier), null) as opp_closed_won_base_tier,
    --revenue per org metric
    iff(sum(rpo.total_paid_org) >= 10, sum(rpo.total_rev), null) as total_rev,
    iff(sum(rpo.total_paid_org) >= 10, sum(rpo.total_paid_org), null) as total_paid_org,
    iff(sum(rpo.total_paid_org) >= 10, sum(rpo.revenue_per_org), null) as revenue_per_org
from final_metrics as f
    left join expected_rate_calculation_tier as e
        on
            f.tier_group = e.tier_group
            and f.channel = e.channel
    left join last_month_revenue_per_org as rpo
        on
            f.channel = rpo.channel
            and f.tier_group = rpo.tier_group
group by 1, 2, 3, 4, 5, 6, 7, 8
