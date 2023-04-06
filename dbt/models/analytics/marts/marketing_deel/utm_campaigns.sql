{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with sf_campaigns as (
    select distinct
        surrogate_campaign_id,
        utm_source,
        utm_medium,
        utm_content,
        utm_term,
        utm_campaign
        -- TODO: When new name generator is in place we will add all campaign properties here, based on UTM_CAMPAIGN
    from {{ ref('stg_salesforce_deel__campaign_members') }}
),

heap_campaigns as (
    select distinct
        surrogate_campaign_id,
        nullif(utm_source, '') as utm_source,
        nullif(utm_medium, '') as utm_medium,
        nullif(utm_content, '') as utm_content,
        nullif(utm_term, '') as utm_term,
        nullif(utm_campaign, '') as utm_campaign
    from {{ ref('base_sessions') }}
)

select * from sf_campaigns
union
select * from heap_campaigns
