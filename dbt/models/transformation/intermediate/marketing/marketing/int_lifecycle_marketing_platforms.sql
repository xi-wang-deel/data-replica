-- int_lifecycle_marketing_platforms

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
  ) }}

-- Import platform data - only braze for now
with braze_base as (
    select * from {{ ref('int_braze_performance') }}
),

marketing_campaigns as (
    select * from {{ ref('int_tmp_marketing_campaigns') }}
),

-- Aggregate braze stats on the model's grain
braze_aggregated as (
    select
        traffic_date as reporting_date,
        'customer_braze_communications' as marketing_program,
        'lifecycle' as marketing_team,
        'braze' as traffic_source,
        coalesce(campaign_id, 'no_campaign_attributed') as campaign_join_key,
        sum(email_sends) as emails_sent,
        sum(email_opens) as emails_opened,
        sum(email_clicks) as emails_clicked,
        sum(email_delivered) as emails_delivered,
        sum(email_unsubscribes) as emails_unsubscribed,
        sum(banner_sends) as banners_sent,
        sum(banner_total_clicks) as banners_clicked,
        sum(banner_dismissals) as banners_unsubscribed,
        sum(banner_impressions) as banners_viewed
    from braze_base
    group by all
),

-- Enrich with additional dimensions
enriched as (
    select
        agg.*,
        coalesce(mc.funnel_stage, 'no_funnel_stage_attributed') as funnel_stage,
        coalesce(mc.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(mc.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        coalesce(mc.segment, 'no_segment_attributed') as segment,
        coalesce(mc.country_code, 'no_country_attributed') as country_code,
        coalesce(mc.deel_region, 'no_region_attributed') as region,
        'no_sub_region_attributed' as sub_region,
        'no_opportunity_type_gtm_attributed' as opportunity_type_gtm
    from braze_aggregated as agg
        left join marketing_campaigns as mc
            on
                agg.traffic_source = mc.utm_source
                and agg.campaign_join_key = mc.campaign_join_key
                and agg.marketing_program = mc.marketing_program
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'funnel_stage', 'marketing_program', 'marketing_team', 'traffic_source',
            'business_unit', 'primary_product_code', 'segment', 'region', 'sub_region', 'country_code', 'campaign_join_key', 'opportunity_type_gtm']) }} as unique_key,
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'funnel_stage', 'marketing_program', 'marketing_team', 'traffic_source',
            'segment', 'region', 'sub_region', 'country_code', 'campaign_join_key', 'opportunity_type_gtm']) }} as unique_key_wo_product,
        *
    from enriched
)

select * from final
