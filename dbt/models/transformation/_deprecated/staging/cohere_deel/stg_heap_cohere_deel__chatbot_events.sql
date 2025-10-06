-- stg_heap_cohere_deel__chatbot_events.sql

{{ config(
    materialized = 'view',
    schema = 'cohere',
    tags = ['hourly'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        event_id,
        session_id,
        _session_id,
        agent_id,
        profile_id,
        _user_id,
        workflow_id,
        zendesk_ticket_id,
        survey_response_id,
        prompt_id,

        -- Strings
        area,
        path,
        page_path,
        iff(event_area = 'App', 'Chat', event_area) as channel,
        event_product,
        event_action,
        event_category,
        page_title,
        workflow_name,
        lower(account) as enduser_profile_type,
        agent_email,
        agent_name,
        category as csat_category,
        response_value,
        root_cause,
        message_contents,
        user_response,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        time as created_at

        -- Semi-structured data

    from {{ source('heap', 'combo_web_app_combo_chatbot_export') }}
)

select *
from final
