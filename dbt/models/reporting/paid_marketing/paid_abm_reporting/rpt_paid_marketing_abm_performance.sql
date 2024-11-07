-- rpt_paid_marketing_abm_performance.sql

{{ config(
    schema = 'marketing',
    unique_key = 'date_campaign_account_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['salesforce']
) }}

with platform_stats_abm as (
    select * from {{ ref('rpt_int_paid_platforms_abm') }}
),

conversions_abm as (
    select * from {{ ref('rpt_int_paid_marketing_abm_conversions') }}
),

final as (
    select
        coalesce(
            platform_stats_abm.date_campaign_account_id,
            conversions_abm.date_campaign_account_id
        ) as date_campaign_account_id,
        coalesce(
            platform_stats_abm.traffic_date,
            conversions_abm.touched_date
        ) as traffic_date,
        coalesce(
            platform_stats_abm.campaign_name,
            conversions_abm.utm_campaign
        ) as utm_campaign,
        coalesce(
            platform_stats_abm.platform_source,
            conversions_abm.utm_source
        ) as utm_source,
        coalesce(
            platform_stats_abm.platform_medium,
            conversions_abm.utm_medium
        ) as utm_medium,
        coalesce(
            platform_stats_abm.account_name,
            conversions_abm.prospect_company
        ) as company_name,
        platform_stats_abm.num_engagements,
        platform_stats_abm.num_clicks,
        platform_stats_abm.num_lp_clicks,
        platform_stats_abm.num_impressions,
        platform_stats_abm.cost,
        conversions_abm.num_touchpoints,
        conversions_abm.num_prospects,
        conversions_abm.num_marketing_qualified,
        conversions_abm.num_sales_ready,
        conversions_abm.num_demo_occurred,
        conversions_abm.num_sales_working,
        conversions_abm.num_downloads,
        conversions_abm.num_opportinities,
        conversions_abm.num_sales_qualified,
        conversions_abm.num_closed_won,
        conversions_abm.pipeline_arr_generated,
        conversions_abm.pipeline_arr_open,
        conversions_abm.closed_won_arr_forecast,
        conversions_abm.realized_revenue,
        conversions_abm.estimated_sqo_arr_forecast

    from
        platform_stats_abm
        full outer join conversions_abm
            on platform_stats_abm.date_campaign_account_id = conversions_abm.date_campaign_account_id
)

select * from final
