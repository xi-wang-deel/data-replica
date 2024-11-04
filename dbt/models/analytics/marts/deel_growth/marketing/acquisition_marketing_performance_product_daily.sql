-- acquisition_marketing_performance_product_daily

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['salesforce']
) }}

with platform_stats as (
    select * from {{ ref('int_acquisition_platforms') }}
),

conversions as (
    select * from {{ ref('int_acquisition_marketing_conversions') }}
),

final as (
    select
        coalesce(
            ps.date_campaign_country_product_id,
            c.date_campaign_country_product_id
        ) as date_campaign_country_product_id,
        coalesce(
            ps.traffic_date,
            c.report_date
        ) as report_date,
        coalesce(
            ps.marketing_program,
            c.marketing_program
        ) as marketing_program,
        coalesce(
            ps.marketing_team,
            c.marketing_team
        ) as marketing_team,
        coalesce(
            ps.campaign_join_key,
            c.utm_campaign
        ) as utm_campaign,
        coalesce(
            ps.iso_country_code_2,
            c.iso_country_code_2
        ) as iso_country_code_2,
        coalesce(
            ps.campaign_sub_region,
            c.sub_region
        ) as sub_region,
        coalesce(
            ps.company_size,
            c.segment
        ) as segment,
        coalesce(
            ps.primary_product_code,
            c.primary_product_code
        ) as primary_product_code,
        ps.cost,
        ps.num_clicks,
        ps.num_impressions,
        ps.num_platform_form_submissions,
        ps.num_attendees,
        ps.num_events,
        c.num_sales_ready_accounts,
        c.num_sales_working_accounts,
        c.num_demo_occurred_accounts,
        c.num_marketing_qualified_accounts,
        c.num_sales_qualified,
        c.num_marketing_direct_sqo,
        c.num_marketing_influenced_sqo,
        c.num_closed_won,
        c.num_marketing_direct_closed_won,
        c.num_marketing_influenced_closed_won,
        c.pipeline_mrr_sales_qualified,
        c.pipeline_mrr_marketing_direct_sqo,
        c.pipeline_mrr_marketing_influenced_sqo,
        c.estimated_arr_forecast_sales_qualified,
        c.estimated_arr_forecast_marketing_direct_sqo,
        c.estimated_arr_forecast_marketing_influenced_sqo
    from
        platform_stats as ps
        full outer join conversions as c
            on ps.date_campaign_country_product_id = c.date_campaign_country_product_id
)

select * from final
