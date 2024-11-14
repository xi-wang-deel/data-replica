-- int_acquisition_platforms

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
  ) }}

with paid_platforms as (
    select
        * exclude date_campaign_country_id,
        null as num_sessions
    from {{ ref('int_paid_platforms') }}
),

website_sessions as (
    select
        session_date as traffic_date,
        null as iso_country_code_2,
        utm_content as ad_name,
        null as campaign_name,
        lower(utm_campaign) as campaign_join_key,
        lower(utm_source) as platform_source,
        lower(utm_medium) as platform_medium,
        null as budget_team,
        null as campaign_id,
        null as num_clicks,
        null as num_impressions,
        null as cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        null as num_platform_video_views,
        null as num_platform_video_views_75,
        null as num_attendees,
        null as num_events,
        null as num_downloads,
        count(session_id) as num_sessions
    from {{ ref('int_website_sessions') }}
    group by all
),

unioned as (
    select * from paid_platforms

    union all

    select * from website_sessions
),

acquisition_marketing_programs as (
    select
        utm_medium,
        utm_source,
        campaign_join_key,
        funnel_stage,
        marketing_program,
        marketing_team,
        company_size,
        primary_product_code,
        business_unit
    from {{ ref('int_marketing_campaigns') }}
),

countries as (
    select
        alpha_2,
        name,
        sub_region
    from {{ ref('int_country') }}
),

/* event though paid_platforms is aggregated, since we replace medium and source with marketing_program, we should re-aggregate to avoid duplicates.
   e.g both facebook&paid-social and linkedin& paid-social are now marketing_program = paid_social
*/
with_marketing_programs as (
    select
        u.traffic_date,
        u.iso_country_code_2,
        u.ad_name,
        u.campaign_join_key,
        u.platform_source,
        coalesce(amp.funnel_stage, 'no_funnel_stage_attributed') as funnel_stage,
        coalesce(amp.marketing_program, 'no_marketing_program_attributed') as marketing_program,
        coalesce(amp.marketing_team, 'no_marketing_team_attributed') as marketing_team,
        coalesce(amp.company_size, 'no_segment_attributed') as company_size,
        coalesce(amp.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        coalesce(amp.business_unit, 'no_business_unit_attributed') as business_unit,
        max(u.campaign_name) as campaign_name,
        max(u.campaign_id) as campaign_id,
        sum(u.num_clicks) as num_clicks,
        sum(u.num_impressions) as num_impressions,
        sum(u.cost) as cost,
        sum(u.num_platform_engagements) as num_platform_engagements,
        sum(u.num_platform_form_submissions) as num_platform_form_submissions,
        sum(u.num_platform_calculate_conversions) as num_platform_conversions,
        sum(u.num_platform_video_views) as num_platform_video_views,
        sum(u.num_platform_video_views_75) as num_platform_video_views_75,
        sum(u.num_attendees) as num_attendees,
        sum(u.num_events) as num_events,
        sum(u.num_downloads) as num_downloads,
        sum(u.num_sessions) as num_sessions
    from unioned as u
        left join acquisition_marketing_programs
            as amp on u.platform_medium = amp.utm_medium
        and u.platform_source = amp.utm_source
        and u.campaign_join_key = amp.campaign_join_key
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['wmp.traffic_date',
                                    'wmp.funnel_stage',
                                    'wmp.marketing_program',
                                    'wmp.marketing_team',
                                    'wmp.campaign_join_key',
                                    'wmp.platform_source',
                                    'wmp.ad_name',
                                    'wmp.iso_country_code_2',
                                    'wmp.primary_product_code',
                                    'c.sub_region',
                                    'wmp.company_size'
                                    ]
                                      ) }} as date_campaign_country_product_id,
        {{ dbt_utils.generate_surrogate_key(['wmp.traffic_date',
                                    'wmp.funnel_stage',
                                    'wmp.marketing_program',
                                    'wmp.marketing_team',
                                    'wmp.campaign_join_key',
                                    'wmp.platform_source',
                                    'wmp.ad_name',
                                    'wmp.iso_country_code_2',
                                    'c.sub_region',
                                    'wmp.company_size'
                                    ]
                                      ) }} as date_campaign_country_id,
        wmp.traffic_date,
        wmp.iso_country_code_2,
        wmp.funnel_stage,
        wmp.marketing_program,
        wmp.marketing_team,
        wmp.campaign_name,
        wmp.campaign_join_key,
        wmp.platform_source,
        wmp.campaign_id,
        wmp.ad_name,
        coalesce(c.sub_region, 'no_sub_region_attributed') as campaign_sub_region,
        wmp.company_size,
        wmp.primary_product_code,
        wmp.num_clicks,
        wmp.num_impressions,
        wmp.cost,
        wmp.num_platform_engagements,
        wmp.num_platform_form_submissions,
        wmp.num_platform_conversions,
        wmp.num_platform_video_views,
        wmp.num_platform_video_views_75,
        wmp.num_attendees,
        wmp.num_events,
        wmp.num_downloads,
        wmp.num_sessions
    from with_marketing_programs as wmp
        left join countries as c
            on wmp.iso_country_code_2 = c.alpha_2
)

select * from final
