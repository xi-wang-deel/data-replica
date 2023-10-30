{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"],
    enabled = False
) }}

select
    day,
    campaign_group,
    channel,
    campaign,
    campaign_region,
    tier,
    channel_group,
    campaign_type,
    ad_name,
    ad_type,
    has_hr_demo,
    impressions,
    clicks,
    engagements,
    conversions,
    spend,
    object_created,
    demo_booked,
    demo_completed,
    converted_to_opp,
    opp_closed_won
--from transformation.dbt_attribution.stg_paid_ads_performance
from {{ ref('stg_paid_ads_performance') }}
