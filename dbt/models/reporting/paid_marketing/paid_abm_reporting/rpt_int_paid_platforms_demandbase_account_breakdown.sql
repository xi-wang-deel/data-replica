-- rpt_int_paid_platforms_demandbase_account_breakdown.sql

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_stats as (
    select * from {{ ref('stg_paid_platforms__paid_platforms_manual_inputs_demandbase_account_breakdown') }}
),

final as (
    select
        unique_key,
        traffic_date,
        campaign_name,
        account_id,
        lower(account_name) as account_name,
        platform_source,
        platform_medium,
        sum(num_clicks) as num_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost
    from campaign_stats
    group by all
)

select * from final
