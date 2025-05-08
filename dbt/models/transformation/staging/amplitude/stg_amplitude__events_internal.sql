-- stg_amplitude__events_internal

{{ config(
    materialized = 'view',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with final as (

    select
        -- IDs
        uuid as event_uuid,
        amplitude_id,
        device_id,
        session_id,
        event_properties['profile_id']::varchar as profile_id,
        event_properties['profile_uuid']::varchar as profile_uuid,
        event_properties['user_id']::varchar as user_id,
        user_id as user_uuid,
        event_properties['contract_oid']::varchar as contract_oid,
        event_properties['organization_id']::varchar as organization_id,
        event_properties['value.payroll_event_id']::varchar as payroll_event_id,

        -- Strings
        country,
        region,
        city,
        event_type,
        event_properties['event_category']::varchar as event_category,
        event_properties['event_area']::varchar as event_area,
        event_properties['event_action']::varchar as event_action,
        event_properties['event_product']::varchar as event_product,
        event_properties['page_domain']::varchar as page_domain,
        event_properties['page_path']::varchar as page_path,
        event_properties['page_url']::varchar as page_url,
        event_properties['page_title']::varchar as page_title,
        event_properties['contract_type']::varchar as contract_type,
        event_properties['product']::varchar as product,
        event_properties['article_name']::varchar as article_name,
        event_properties['feature']::varchar as feature,
        user_properties['referrer']::varchar as referrer,

        -- Timestamps
        event_time as event_at,
        client_event_time as client_event_at
    from {{ source('amplitude', 'events_100003294') }}

)

select *
from final
