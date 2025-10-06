-- rpt_paid_marketing_abm_performance

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['daily']
) }}

with platform_stats_abm as (
    select * from {{ ref('rpt_int_paid_platforms_abm') }}
),

-- For ABM accounts, we don't look for touchpoints but only want to include conversions that have at least one impression in the last 90 days
conversions_abm as (
    select * from {{ ref('rpt_int_paid_marketing_abm_conversions') }} as conversions
    where exists(select 1 from {{ ref('rpt_int_paid_platforms_abm') }} as platform_stats
                 where platform_stats.account_name = conversions.account_name
                    and platform_stats.num_impressions > 0
                    and conversions.reporting_date between platform_stats.reporting_date and platform_stats.reporting_date + interval '90 day'
                )
),

final as (
    select
        coalesce(platform_stats_abm.unique_key, conversions_abm.unique_key) as unique_key,
        coalesce(platform_stats_abm.reporting_date, conversions_abm.reporting_date) as reporting_date,
        platform_stats_abm.campaign_join_key,
        platform_stats_abm.traffic_source,
        platform_stats_abm.marketing_program,
        coalesce(platform_stats_abm.account_name, conversions_abm.account_name) as account_name,
        coalesce(platform_stats_abm.num_engagements, 0) as num_engagements,
        coalesce(platform_stats_abm.num_clicks, 0) as num_clicks,
        coalesce(platform_stats_abm.num_lp_clicks, 0) as num_lp_clicks,
        coalesce(platform_stats_abm.num_impressions, 0) as num_impressions,
        coalesce(platform_stats_abm.cost, 0) as cost,
        coalesce(conversions_abm.prospects_sales_ready, 0) as prospects_sales_ready,
        coalesce(conversions_abm.prospects_demo_occurred, 0) as prospects_demo_occurred,
        coalesce(conversions_abm.prospects_sales_working, 0) as prospects_sales_working,
        coalesce(conversions_abm.opportunities_sales_qualified, 0) as opportunities_sales_qualified,
        coalesce(conversions_abm.opportunities_won, 0) as opportunities_won,
        coalesce(conversions_abm.pipeline_mrr, 0) as pipeline_mrr,
        coalesce(conversions_abm.estimated_arr_forecast, 0) as estimated_arr_forecast
    from
        platform_stats_abm
        full outer join conversions_abm
            on platform_stats_abm.unique_key = conversions_abm.unique_key
)

select * from final
