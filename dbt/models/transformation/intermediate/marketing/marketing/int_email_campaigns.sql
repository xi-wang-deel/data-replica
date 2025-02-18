-- int_email_campaigns.sql

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

with sendgrid_raw_campaigns as (
    select * from {{ ref('stg_deel_email__sendgrid_email_campaigns') }}
),

hubspot_raw_campaigns as (
    select * from {{ ref('base_hubspot_deel__email_events') }}
    where email_event = 'Sent'
),

sendgrid_campaigns as (
    select
        'sendgrid' as utm_source,
        'email' as utm_medium,
        'prospect_email' as marketing_program,
        'lifecycle' as marketing_team,
        email_campaign_id::varchar as campaign_id,
        lower(email_campaign_name) as campaign_name,
        lower(email_campaign_id::varchar) as campaign_join_key,
        null as created_at,
        null as last_seen_at
    from sendgrid_raw_campaigns
),

hubspot_campaigns as (
    select
        'hubspot' as utm_source,
        'email' as utm_medium,
        'prospect_email' as marketing_program,
        'lifecycle' as marketing_team,
        email_campaign_id::varchar as campaign_id,
        lower(max_by(email_campaign_name, created_at)) as campaign_name,
        lower(email_campaign_id::varchar) as campaign_join_key,
        null as created_at,
        null as last_seen_at
    from hubspot_raw_campaigns
    group by all
),

final as (
    select * from sendgrid_campaigns
    union
    select * from hubspot_campaigns
)

select * from final
