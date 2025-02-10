-- int_tmp_paid_marketing_platforms

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
  ) }}

-- Import CTEs
with paid_platforms as (
    select * from {{ ref('int_paid_platforms') }}
),

marketing_campaigns as (
    select * from {{ ref('int_tmp_marketing_campaigns') }}
),

-- Aggregate platform stats on the model's grain
paid_platforms_programs as (
    select
        pp.traffic_date as reporting_date,
        coalesce(mc.funnel_stage, 'no_funnel_stage_attributed') as funnel_stage,
        pp.marketing_program,
        coalesce(pp.platform_source, 'no_traffic_source_attributed') as traffic_source,
        coalesce(pp.iso_country_code_2, 'no_country_attributed') as country_code,
        coalesce(pp.campaign_join_key, 'no_campaign_attributed') as campaign_join_key,
        coalesce(pp.ad_name, 'no_ad_attributed') as ad_name,
        sum(pp.num_clicks) as clicks,
        sum(pp.num_impressions) as impressions,
        sum(pp.cost) as cost,
        sum(pp.num_platform_engagements) as platform_engagements,
        sum(pp.num_platform_form_submissions) as platform_form_submissions,
        sum(pp.num_platform_calculate_conversions) as platform_calculate_conversions,
        sum(pp.num_platform_video_views) as platform_video_views,
        sum(pp.num_platform_video_views_75) as platform_video_views_75,
        sum(pp.num_downloads) as downloads,
        sum(pp.num_attendees) as attendees
    from
        paid_platforms as pp
        inner join marketing_campaigns as mc
            on
                pp.platform_source = mc.utm_source
                and pp.campaign_join_key = mc.campaign_join_key
                and pp.marketing_program = mc.marketing_program
    where (mc.marketing_team = 'paid' or mc.marketing_program = 'regional')
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'funnel_stage', 'marketing_program', 'traffic_source',
            'country_code', 'campaign_join_key', 'ad_name']) }} as unique_key,
        reporting_date,
        funnel_stage,
        marketing_program,
        traffic_source,
        country_code,
        campaign_join_key,
        ad_name,
        impressions,
        clicks,
        cost,
        platform_engagements,
        platform_form_submissions,
        platform_calculate_conversions,
        platform_video_views,
        platform_video_views_75,
        downloads,
        attendees
    from
        paid_platforms_programs
)

select * from final
