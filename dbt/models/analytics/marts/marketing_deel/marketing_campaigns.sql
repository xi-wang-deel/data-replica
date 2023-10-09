{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with email_campaigns as (
    select
        *,
        1 as priority
    from {{ ref('email_campaigns') }}
),

paid_platform_campaigns as (
    select
        platform_source,
        platform_medium,
        campaign_id,
        campaign_name,
        campaign_join_key,
        min(traffic_date) as created_at,
        max(traffic_date) as last_seen_at,
        1 as priority
    from {{ ref('int_paid_platforms') }}
    group by 1,2,3,4,5,8
),

utm_campaigns as (
    select
        *,
        2 as priority
    from {{ ref('int_utm_campaigns') }}
),

unioned as (
    select * from email_campaigns
    union
    select * from paid_platform_campaigns
    union
    select * from utm_campaigns
),

google_campaigns_fixed as (
    -- Due to our campaign name generator naming, YT campaigns come through as YT on Attribution but Google on Platform,
    -- We override the platform value upstream, so have to set it back to the original value here for the qualify to
    -- work
    select
        *,
        iff(utm_source = 'youtube', 'google', utm_source) as corrected_utm_source,
        iff(utm_medium in ('paid-video', 'display'), 'paid-search', utm_medium) as corrected_utm_medium
    from unioned
),

deduped as (
    select *
    from google_campaigns_fixed
    qualify row_number() over (partition by corrected_utm_source, corrected_utm_medium, lower(campaign_join_key)
                               order by priority asc, last_seen_at desc) = 1
),

with_extracted_fields as (
    select
        utm_source,
        utm_medium,
        campaign_id,
        campaign_name,
        campaign_join_key,
        created_at,
        last_seen_at,
        split_part(campaign_name, '_', 1) as geo_info,
        split_part(campaign_name, '_', 2) as campaign_group,
        split_part(campaign_name, '_', 3) as campaign_type,
        split_part(campaign_name, '_', 4) as vendor,
        split_part(campaign_name, '_', 5) as ad_type,
        split_part(campaign_name, '_', 6) as campaign_details,
        split_part(campaign_name, '_', 7) as campaign_category,
        split_part(campaign_name, '_', 8) as company_size
    from deduped
),

final as (
    select
        *,
        split_part(geo_info, '-', 1) as region,
        split_part(geo_info, '-', 2) as tier,
        split_part(geo_info, '-', 3) as country_code,
        split_part(campaign_details, '-', 1) as audience,
        split_part(campaign_details, '-', 2) as targeting,
        split_part(campaign_details, '-', 3) as other_details
    from with_extracted_fields
)

select * from final
