-- email_campaigns.sql

{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with sendgrid_raw_campaigns as (
    select * from {{ ref('stg_deel_email__sendgrid_email_campaigns') }}
),

hubspot_raw_campaigns as (
    select * from {{ ref('stg_deel_email__hubspot_email_campaigns') }}
),

sendgrid_campaigns as (
    select
        'sendgrid' as utm_source,
        'email' as utm_medium,
        email_campaign_id as campaign_id,
        email_campaign_name as campaign_name,
        email_campaign_id::varchar as campaign_join_key,
        null as created_at,
        null as last_seen_at
    from sendgrid_raw_campaigns
),

hubspot_campaigns as (
    select
        'hubspot' as utm_source,
        'email' as utm_medium,
        email_campaign_id as campaign_id,
        email_campaign_name as campaign_name,
        email_campaign_id::varchar as campaign_join_key,
        null as created_at,
        null as last_seen_at
    from hubspot_raw_campaigns
),

final as (
    select * from sendgrid_campaigns
    union
    select * from hubspot_campaigns
)

select * from final
