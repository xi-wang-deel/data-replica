{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with email_campaigns as (
    select * from {{ ref('email_campaigns') }}
),

paid_platform_campaigns as (
    select
        platform_source,
        platform_medium,
        campaign_id,
        campaign_name,
        campaign_join_key,
        null as created_at,
        max(traffic_date) as last_seen_at
    from {{ ref('int_paid_platforms') }}
    {{ dbt_utils.group_by(n=6) }}
),

unioned as (
    select * from email_campaigns
    union
    select * from paid_platform_campaigns
),

deduped as (
    select *
    from unioned
    qualify row_number() over (partition by utm_source, utm_medium, campaign_join_key order by last_seen_at desc) = 1
),

with_extracted_fields as (
    select
        *,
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
        split_part(campaign_details, '-', 1) as other_details
    from with_extracted_fields
)

select * from final
