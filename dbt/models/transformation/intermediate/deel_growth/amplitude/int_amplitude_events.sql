-- int_amplitude_events.sql

{{ config(
    schema = 'marketing',
    materialized = 'incremental',
    unique_key = 'event_uuid',
    tags = ['salesforce'],
    on_schema_change='sync_all_columns'
) }}

with events as (
    select *
    from {{ ref('stg_amplitude__events') }}
    {% if is_incremental() %}
        where event_at >= dateadd(
            'day',
            -1,
            (select max(event_at)::date from {{ this }})
        )
        and event_at <= current_date
    {% endif %}
),

final as (
    select
        -- IDs
        event_uuid,
        amplitude_id,
        session_id,
        _session_id,
        organization_id,
        user_uuid,
        user_id,
        contractor_profile_uuid,
        client_profile_uuid,
        employee_profile_uuid,
        direct_employee_profile_uuid,
        hris_employee_profile_uuid,
        peo_employee_profile_uuid,
        profile_id,
        zendesk_ticket_id,
        agent_id,

        -- Strings
        page_domain,
        page_location,
        page_path,
        page_url,
        page_title,
        event_type,
        account_type,
        country,
        region,
        city,
        response_value,
        agent_name,
        agent_email,
        prompt_type,
        prompt,
        category,
        event_area,
        event_action,
        event_category,
        product,
        event_product,
        slide_name,
        article_name,
        contract_oid,

        -- Booleans
        is_deel_internal,

        -- Timestamps
        event_at,
        client_event_at
    from events
)

select * from final
