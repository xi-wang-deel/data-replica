-- int_acquisition_platforms

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
  ) }}

with paid_platforms as (
    select * from {{ ref('int_paid_platforms') }}
),

-- get only the programs needed
acquisition_marketing_programs as (
    select
        utm_medium,
        utm_source,
        campaign_join_key,
        marketing_program,
        marketing_team,
        company_size,
        primary_product_code,
        business_unit
    from {{ ref('int_marketing_campaigns') }}
    where
        marketing_program in
        ('paid_brand_search', 'paid_social', 'paid_search', 'paid_other', 'listicle_leadbuy_listing', 'prospect_email', 'event')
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
        pp.traffic_date,
        pp.iso_country_code_2,
        pp.ad_name,
        pp.campaign_name,
        pp.campaign_join_key,
        amp.marketing_program,
        amp.marketing_team,
        amp.company_size,
        amp.primary_product_code,
        amp.business_unit,
        max(pp.campaign_id) as campaign_id,
        sum(pp.num_clicks) as num_clicks,
        sum(pp.num_impressions) as num_impressions,
        sum(pp.cost) as cost,
        sum(pp.num_platform_engagements) as num_platform_engagements,
        sum(pp.num_platform_form_submissions) as num_platform_form_submissions,
        sum(pp.num_platform_calculate_conversions) as num_platform_calculate_conversions,
        sum(pp.num_platform_video_views) as num_platform_video_views,
        sum(pp.num_platform_video_views_75) as num_platform_video_views_75,
        sum(pp.num_attendees) as num_attendees,
        sum(pp.num_events) as num_events
    from paid_platforms as pp
        inner join acquisition_marketing_programs
            as amp on pp.platform_medium = amp.utm_medium
        and pp.platform_source = amp.utm_source
        and pp.campaign_join_key = amp.campaign_join_key
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['wmp.traffic_date',
                                    'wmp.marketing_program',
                                    'wmp.marketing_team',
                                    'wmp.campaign_join_key',
                                    'wmp.ad_name',
                                    'wmp.iso_country_code_2',
                                    'wmp.primary_product_code',
                                    'c.sub_region',
                                    'wmp.company_size'
                                    ]
                                      ) }} as date_campaign_country_product_id,
        {{ dbt_utils.generate_surrogate_key(['wmp.traffic_date',
                                    'wmp.marketing_program',
                                    'wmp.marketing_team',
                                    'wmp.campaign_join_key',
                                    'wmp.ad_name',
                                    'wmp.iso_country_code_2',
                                    'c.sub_region',
                                    'wmp.company_size'
                                    ]
                                      ) }} as date_campaign_country_id,
        wmp.traffic_date,
        wmp.iso_country_code_2,
        wmp.marketing_program,
        wmp.marketing_team,
        wmp.campaign_name,
        wmp.campaign_join_key,
        wmp.campaign_id,
        wmp.ad_name,
        c.sub_region as campaign_sub_region,
        wmp.company_size,
        wmp.primary_product_code,
        wmp.num_clicks,
        wmp.num_impressions,
        wmp.cost,
        wmp.num_platform_engagements,
        wmp.num_platform_form_submissions,
        wmp.num_platform_calculate_conversions,
        wmp.num_platform_video_views,
        wmp.num_platform_video_views_75,
        wmp.num_attendees,
        wmp.num_events
    from with_marketing_programs as wmp
        left join countries as c
            on wmp.iso_country_code_2 = c.alpha_2
)

select * from final
