-- stg_legalpad_hubspot__contact.sql

{{
  config(
    materialized = 'view',
    schema = 'hubspot_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
        -- IDs
        ID as hs_contact_id,
        PROPERTY_SALESFORCE_LEAD_ID_FOR_DATA_WAREHOUSE as hs_salesforceleadid,

        -- Strings
        PROPERTY_lifecyclestage as hs_lifecyclestage,
        PROPERTY_event_name as hs_event_name,
        PROPERTY_LATEST_EVENT_NAME as hs_latest_event_name,
        PROPERTY_HS_LATEST_SOURCE as hs_latest_source,
        PROPERTY_HS_LATEST_SOURCE_DATA_1 as hs_latest_source_data_1,
        PROPERTY_HS_LATEST_SOURCE_DATA_2 as hs_latest_source_data_2,
        PROPERTY_hs_google_click_id as hs_google_click_id,
        PROPERTY_HS_ANALYTICS_FIRST_REFERRER as hs_analytics_first_referrer,
        PROPERTY_HS_ANALYTICS_LAST_REFERRER as hs_analytics_last_referrer,
        PROPERTY_HS_ANALYTICS_SOURCE_DATA_1 as hs_analytics_source_data_1,
        PROPERTY_HS_ANALYTICS_SOURCE_DATA_2 as hs_analytics_source_data_2,
        PROPERTY_HS_ANALYTICS_FIRST_URL as hs_analytics_first_url,
        PROPERTY_HS_ANALYTICS_LAST_URL as hs_analytics_second_url,
        PROPERTY_CALENDLYCREATED_C as property_calendlycreated,

        -- Numerics
        PROPERTY_HS_SOCIAL_FACEBOOK_CLICKS as hs_social_facebook_clicks,
        PROPERTY_HS_SOCIAL_LINKEDIN_CLICKS as hs_social_linkedin_clicks,
        PROPERTY_HS_SOCIAL_TWITTER_CLICKS as hs_social_twitter_clicks,
        PROPERTY_HS_TIME_IN_LEAD as hs_time_in_lead,
        PROPERTY_HS_TIME_IN_OPPORTUNITY as hs_time_in_opportunity,
        PROPERTY_HS_TIME_IN_SUBSCRIBER as hs_time_in_subscriber,
        PROPERTY_HS_TIME_TO_FIRST_ENGAGEMENT as hs_time_to_first_engagement,
        PROPERTY_HS_TIME_IN_MARKETINGQUALIFIEDLEAD as hs_time_in_marketingqualifiedlead,
        PROPERTY_HS_TIME_TO_MOVE_FROM_LEAD_TO_CUSTOMER as hs_time_move_from_lead_to_customer,
        PROPERTY_HS_TIME_TO_MOVE_FROM_MARKETINGQUALIFIEDLEAD_TO_CUSTOMER as hs_time_move_from_marketingqualifiedlead_to_customer,
        PROPERTY_HS_TIME_TO_MOVE_FROM_SUBSCRIBER_TO_CUSTOMER as hs_time_move_from_subscriber_to_customer,
        PROPERTY_HS_TIME_TO_MOVE_FROM_OPPORTUNITY_TO_CUSTOMER as hs_time_move_from_opportunity_to_customer,

        -- Dates
        PROPERTY_createdate as hs_createdate,
        _FIVETRAN_SYNCED as fivetran_synced
    from {{ source('hubspot_legalpad', 'contact') }}
    where _FIVETRAN_DELETED = false
    )
select *
from source