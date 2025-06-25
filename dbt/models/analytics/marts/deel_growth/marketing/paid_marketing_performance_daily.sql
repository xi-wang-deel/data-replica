-- paid_marketing_performance_daily

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['bi_daily']
) }}

{% set opportunity_types = ['new_logo', 'expansion', 'cross_sell', 'returning_logo', 'no_products'] %}

with platforms as (
    select * from {{ ref('int_tmp_paid_marketing_platforms') }}
),

conversions as (
    select * from {{ ref('int_tmp_paid_marketing_conversions') }}
),

final as (
    select
        coalesce(platforms.unique_key, conversions.unique_key) as unique_key,
        coalesce(platforms.reporting_date, conversions.reporting_date) as reporting_date,
        coalesce(platforms.funnel_stage, conversions.funnel_stage) as funnel_stage,
        coalesce(platforms.marketing_program, conversions.marketing_program) as marketing_program,
        coalesce(platforms.traffic_source, conversions.traffic_source) as traffic_source,
        coalesce(platforms.country_code, conversions.country_code) as country_code,
        coalesce(platforms.campaign_join_key, conversions.campaign_join_key) as campaign_join_key,
        coalesce(platforms.ad_name, conversions.ad_name) as ad_name,
        platforms.impressions,
        platforms.clicks,
        platforms.cost,
        platforms.platform_engagements,
        platforms.platform_form_submissions,
        platforms.platform_calculate_conversions,
        platforms.platform_video_views,
        platforms.platform_video_views_75,
        platforms.downloads,
        platforms.attendees,
        conversions.touchpoints,
        conversions.prospects,
        conversions.prospects_sales_ready,
        conversions.prospects_sales_working,
        conversions.prospects_demo_occurred,
        conversions.prospects_demo_occurred_marketing_direct,
        conversions.prospects_demo_occurred_marketing_influenced,
        {% for opportunity_type in opportunity_types %}
            conversions.opportunities_{{ opportunity_type }}_sales_qualified,
            conversions.opportunities_{{ opportunity_type }}_won,
            conversions.pipeline_mrr_{{ opportunity_type }},
            conversions.estimated_arr_forecast_{{ opportunity_type }}
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from
        platforms
        full outer join conversions
            on platforms.unique_key = conversions.unique_key
)

select * from final
