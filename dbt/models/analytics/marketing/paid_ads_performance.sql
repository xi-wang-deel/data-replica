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
    campaign_type,
    campaign_group,
    ad_type,
    channel,
    impressions,
    clicks,
    engagements,
    conversions,
    spend,
    leads,
    demos_booked,
    demos_completed,
    demos_converted,
    demos_closed
--from transformation.dbt_attribution.stg_paid_ads_performance
from {{ ref('stg_paid_ads_performance') }}