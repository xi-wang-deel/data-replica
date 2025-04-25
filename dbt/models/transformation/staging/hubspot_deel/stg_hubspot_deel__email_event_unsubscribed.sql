-- stg_hubspot_deel__email_event_unsubscribed

{{
  config(
    materialized = 'view',
    schema = 'hubspot_deel',
    tags = ['salesforce']
  )
}}


select
    -- IDs
    id as email_event_id,
    property_hs_email_campaign_id as email_campaign_id,
    property_hs_email_scheduled_id as email_chain_id, --> sent by id
    objectid as recipient_id,
    property_hs_app_id as app_id,
    property_hs_email_meta_content_id as email_content_id,

    -- Strings
    'Opted Out' as email_event,

    -- Timestamps
    occurredat as created_at

from {{ source('hubspot_deel_data_share', 'events_updated_email_subscription_status_v2') }}
