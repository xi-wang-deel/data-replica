-- stg_deel_community__community_bulk_data.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_community',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        document_id,
        visit_id,
        visitor_id,
        conversation_uid,
        board_uid,
        user_uid,
        user_sso_id as profile_id,
        survey_id,
        target_user_uid,
        message_uid,
        badge_uid,

        -- Strings
        action_key,
        community_app,
        request_geo_city,
        request_geo_country,
        request_geo_country_code,
        request_geo_geohash,
        request_geo_postal,
        request_geo_region,
        request_geo_timezone,
        request_geo_latitude,
        request_geo_longitude,
        request_url_host,
        request_device,
        request_headers_user_agent,
        request_headers_referrer_url,
        user_community_role_name,
        results_present,
        search_entity_type,
        search_terms,
        search_has_results,
        search_page_number,
        search_filters,
        search_location,
        user_community_rank_name,
        conversation_title,
        board_title,
        target_user_community_rank_name,
        target_user_community_role_name,
        message_subject,
        message_type,
        labels,
        tags,
        badge_title,
        request_headers_referrer_host,
        survey_response,
        survey_type,
        target_user_registration_status,

        -- Numerics
        event_time_ms,
        action_duration,
        action_span_seconds,
        action_weight,

        -- Booleans
        action_is_solution_view as is_action_solution_view,
        message_is_topic as is_message_topic,
        badge_is_retroactive as is_badge_retroactive,
        action_is_moderator_action as is_moderator_action,

        -- Dates

        -- Timestamps
        user_login,
        target_user_login,
        badge_activation_date,
        _audit_created_date

        -- Semi-Structured Data

    from {{ source('deel_community', 'deel_communities_bulk_data') }}
    where visit_id is not null
)

select *
from final
