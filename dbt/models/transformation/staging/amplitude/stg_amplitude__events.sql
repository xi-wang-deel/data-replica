-- stg_amplitude_events.sql

{{ config(
    materialized = 'view',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with source as (
    select * from {{ source('amplitude', 'events_100002313') }}
),

final as (
    select
        -- IDs
        uuid as event_uuid,
        amplitude_id,
        device_id,
        session_id,
        case when user_properties:account = 'CONTRACTOR' then event_properties:profile_id end as contractor_profile_id,
        case when user_properties:account = 'CLIENT' then event_properties:profile_id end as client_profile_id,
        user_id,

        -- Strings
        country,
        region,
        city,
        event_type,
        user_properties:utm_source::varchar as utm_source,
        user_properties:utm_medium::varchar as utm_medium,
        user_properties:utm_campaign::varchar as utm_campaign,
        user_properties:utm_content::varchar as utm_content,
        user_properties:utm_term::varchar as utm_term,
        user_properties:account as account_type,
        event_properties:page_domain::varchar as page_domain,
        event_properties:page_location::varchar as page_location,
        event_properties:page_path::varchar as page_path,
        event_properties:page_url::varchar as page_url,
        event_properties:page_title::varchar as page_title,

        -- Booleans
        event_properties:deel_internal::varchar as is_deel_internal,

        -- Timestamps
        event_time as event_at,
        client_event_time as client_event_at
    from source
)

select * from final
