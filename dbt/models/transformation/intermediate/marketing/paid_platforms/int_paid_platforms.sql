-- int_paid_platforms

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
  ) }}

with bing as (
    select * from {{ ref('int_paid_platforms_bing') }}
),

bench as (
    select * from {{ ref('int_paid_platforms_bench') }}
),

capterra as (
    select * from {{ ref('int_paid_platforms_capterra') }}
),

google as (
    select * from {{ ref('int_paid_platforms_google') }}
),

facebook as (
    select * from {{ ref('int_paid_platforms_facebook') }}
),

linkedin as (
    select * from {{ ref('int_paid_platforms_linkedin') }}
),

peoplemanagingpeople as (
    select * from {{ ref('int_paid_platforms_peoplemanagingpeople') }}
),

quora as (
    select * from {{ ref('int_paid_platforms_quora') }}
),

tiktok as (
    select * from {{ ref('int_paid_platforms_tiktok') }}
),

manual_inputs as (
    select * from {{ ref('int_paid_platforms_manual_inputs') }}
),

mvfglobal as (
    select * from {{ ref('int_paid_platforms_mvfglobal') }}
),

stackadapt as (
    select * from {{ ref('int_paid_platforms_stackadapt') }}
),

salesforce_campaigns as (
    select * from {{ ref('int_paid_platforms_salesforce_campaigns') }}
),

-- Import CTEs for extra dimensions
category_mapping as (
    select * from {{ ref('business_unit_campaign_category_mapping') }}
),

marketing_programs as (
    select * from {{ ref('int_marketing_programs') }}
),

countries as (
    select * from {{ ref('int_country') }}
),

unioned as (
    select * from bing
    union all
    select * from bench
    union all
    select * from capterra
    union all
    select * from google
    union all
    select * from facebook
    union all
    select * from linkedin
    union all
    select * from peoplemanagingpeople
    union all
    select * from quora
    union all
    select * from tiktok
    union all
    select * from manual_inputs
    union all
    select * from mvfglobal
    union all
    select * from stackadapt
    union all
    select * from salesforce_campaigns
),

aggregated as (
    select
        traffic_date,
        upper(iso_country_code_2) as iso_country_code_2,
        lower(ad_name) as ad_name,
        lower(iff(contains(ad_name, '_'), split_part(ad_name, '_', 2), null)) as ad_category,
        lower(campaign_name) as campaign_name,
        lower(campaign_join_key) as campaign_join_key,
        is_free_spend,
        -- campaign name part 6 is 'campaign details' of which part 2 is 'target'
        coalesce(lower(split_part(split_part(campaign_name, '_', 6), '-', 2)) = 'abm', false) as is_abm_campaign,
        -- campaign name part 3 is 'campaign type'
        coalesce(lower(split_part(campaign_name, '_', 3)) = 'searchbrand', false) as is_searchbrand_type,
        platform_source,
        platform_medium,
        {{ dbt_utils.generate_surrogate_key(
            ['platform_medium', 'platform_source', 'is_searchbrand_type', 'is_abm_campaign']
        ) }} as marketing_program_unique_key,
        budget_team,
        max(campaign_id) as campaign_id,
        sum(num_clicks) as num_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost,
        sum(num_platform_engagements) as num_platform_engagements,
        sum(num_platform_form_submissions) as num_platform_form_submissions,
        sum(num_platform_calculate_conversions) as num_platform_calculate_conversions,
        sum(num_platform_video_views) as num_platform_video_views,
        sum(num_platform_video_views_75) as num_platform_video_views_75,
        sum(num_attendees) as num_attendees,
        sum(num_events) as num_events,
        sum(num_downloads) as num_downloads
    from unioned
    group by all
),

enriched as (
    select
        a.* exclude (ad_category, marketing_program_unique_key),
        coalesce(cm.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(cm.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        coalesce(mp.marketing_program, 'no_marketing_program_attributed') as marketing_program,
        coalesce(mp.marketing_team, 'no_marketing_team_attributed') as marketing_team,
        coalesce(c.deel_region, 'no_region_attributed') as region,
        coalesce(c.sub_region, 'no_sub_region_attributed') as sub_region
    from aggregated as a
        left join category_mapping as cm
            on a.ad_category = cm.domain_product_name
        left join marketing_programs as mp
            on a.marketing_program_unique_key = mp.unique_key
        left join countries as c
            on a.iso_country_code_2 = c.alpha_2
),

-- TODO: once old paid perf models deprecated, remove and replace budget_team with marketing_team
final as (
    select
        {{ dbt_utils.generate_surrogate_key(['traffic_date',
                                    'budget_team',
                                    'platform_source',
                                    'platform_medium',
                                    'campaign_join_key',
                                    'ad_name',
                                    'iso_country_code_2'
                                    ]
                                      ) }} as date_campaign_country_id,
        *
    from enriched
)

select * from final
