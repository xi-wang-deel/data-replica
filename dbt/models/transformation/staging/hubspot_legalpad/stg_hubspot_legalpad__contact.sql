-- stg_hubspot_legalpad__contact.sql

{{
  config(
    materialized = 'view',
    schema = 'hubspot_legalpad',
    tags = ['legalpad'],
    enabled = false
  )
}}

with source as (
    select
        -- ids
        id as hs_contact_id,
        property_salesforce_lead_id_for_data_warehouse as hs_salesforceleadid,

        -- strings
        property_lifecyclestage as hs_lifecyclestage,
        property_event_name as hs_event_name,
        property_latest_event_name as hs_latest_event_name,
        property_hs_latest_source as hs_latest_source,
        property_hs_latest_source_data_1 as hs_latest_source_data_1,
        property_hs_latest_source_data_2 as hs_latest_source_data_2,
        property_hs_google_click_id as hs_google_click_id,
        property_hs_analytics_first_referrer as hs_analytics_first_referrer,
        property_hs_analytics_last_referrer as hs_analytics_last_referrer,
        property_hs_analytics_source_data_1 as hs_analytics_source_data_1,
        property_hs_analytics_source_data_2 as hs_analytics_source_data_2,
        property_hs_analytics_first_url as hs_analytics_first_url,
        property_hs_analytics_last_url as hs_analytics_second_url,
        property_calendlycreated_c as property_calendlycreated,

        -- numerics
        property_hs_social_facebook_clicks as hs_social_facebook_clicks,
        property_hs_social_linkedin_clicks as hs_social_linkedin_clicks,
        property_hs_social_twitter_clicks as hs_social_twitter_clicks,
        property_hs_time_in_lead as hs_time_in_lead,
        property_hs_time_in_opportunity as hs_time_in_opportunity,
        property_hs_time_in_subscriber as hs_time_in_subscriber,
        property_hs_time_to_first_engagement as hs_time_to_first_engagement,
        property_hs_time_in_marketingqualifiedlead as hs_time_in_marketingqualifiedlead,
        property_hs_time_to_move_from_lead_to_customer as hs_time_move_from_lead_to_customer,
        property_hs_time_to_move_from_marketingqualifiedlead_to_customer as hs_time_move_from_marketingqualifiedlead_to_customer,
        property_hs_time_to_move_from_subscriber_to_customer as hs_time_move_from_subscriber_to_customer,
        property_hs_time_to_move_from_opportunity_to_customer as hs_time_move_from_opportunity_to_customer,

        -- dates
        property_createdate as hs_createdate,
        _fivetran_synced as fivetran_synced
    from {{ source('hubspot_legalpad', 'contact') }}
    where _fivetran_deleted = false
    )

select *
from source
