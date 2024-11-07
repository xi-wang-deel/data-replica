-- rpt_int_paid_platforms_linkedin_account_breakdown.sql

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_stats as (
    select * from {{ ref('stg_paid_platforms__funnel_data_linkedin_account_breakdown') }}
),

final as (
    select
        unique_key,
        traffic_date,
        campaign_id,
        campaign_name,
        account_id,
        lower(account_name) as account_name,
        'linkedin' as platform_source,
        case
            when split_part(split_part(campaign_name, '_', 6), '-', 3) = 'ctv' then 'ctv' else 'paid-social'
        end as platform_medium,
        sum(num_engagements) as num_engagements,
        sum(num_clicks) as num_clicks,
        sum(num_lp_clicks) as num_lp_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost
    from campaign_stats
    where traffic_date is not null
    group by all
)

select * from final
