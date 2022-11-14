{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

select
    day,
    ad_name,
    campaign,
    campaign_region,
    tier,
    campaign_type,
    campaign_group,
    ad_type,
    channel_group,
    channel,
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