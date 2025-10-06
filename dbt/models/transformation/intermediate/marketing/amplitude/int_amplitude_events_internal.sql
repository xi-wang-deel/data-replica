-- int_amplitude_events_internal

{{ config(
    schema = 'marketing',
    materialized = 'incremental',
    transient = false,
    unique_key = 'event_uuid',
    tags = ['salesforce'],
    on_schema_change='sync_all_columns',
) }}

with events as (

    select *
    from {{ ref('stg_amplitude__events_internal') }}
    {% if is_incremental() %}  --noqa
    where event_at >= (select max(event_at)::date from {{ this }}) - interval '1 day' --noqa
    {% endif %}  --noqa

),

final as (

    select
        -- IDs
        event_uuid,
        amplitude_id,
        device_id,
        session_id,
        profile_id,
        profile_uuid,
        user_id,
        user_uuid,
        contract_oid,
        organization_id,
        payroll_event_id,

        -- Strings
        country,
        region,
        city,
        event_type,
        event_category,
        event_area,
        event_action,
        event_product,
        page_domain,
        page_path,
        page_url,
        page_title,
        contract_type,
        product,
        article_name,
        feature,
        referrer,

        -- Timestamps
        event_at,
        client_event_at
    from events

)

select *
from final
