-- int_hubspot_webinar_events

{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

/* Currently event data is split across two tables:
- objects_marketing_event_attendances captures DEEL WEBINARS from INTEGRATIONS like Swoogo,
- objects_marketing_event_list_uploads captures OTHER MARKETING EVENTS from MANUAL LIST UPLOADS.

In progress:
These two sources will be unified into objects_marketing_event_list_uploads.

Until completed, a manual whitelist identifies specific deel webinar events ensure comprehensive data coverage and to prevent duplicates from both sources.
*/
{% set deel_webinars_manual_upload_whitelist =
    ('the roi of payroll transformation: lessons from global companies', 'scaling your business globally: challenges, strategies and opportunities',
    'real-time payroll: discover game-changing payroll speeds', 'master global payroll: strategies for payroll leaders', 'can global payroll truly exist?')
%}

-- records coming from integrations like Swoogo
with integration_events as (
    select * from {{ ref('stg_hubspot_deel__marketing_events_attendances') }}
    -- Filter out dirty events from the future, so that they don't throw off max(event_at) in the next step
    where
        event_attended_at::date <= current_date
        and event_attendance_status in ('registered', 'attended')
),

integration_events_to_contacts as (
    select * from {{ ref('stg_hubspot_deel__marketing_events_attendances_to_contacts') }}
),

-- records coming from manual uploads
manual_uploads_events as (
    select * from {{ ref('stg_hubspot_deel__marketing_event_list_uploads') }}
    -- Filter out dirty events from the future, so that they don't throw off max(event_at) in the next step
    where
        event_at::date <= current_date
        and event_at::date >= '2025-07-01'
        and event_status in ('registered', 'attended')
        and event_type = 'deel_hosted_webinar'
        and event_name in {{ deel_webinars_manual_upload_whitelist }}
),

manual_uploads_events_to_contacts as (
    select * from {{ ref('stg_hubspot_deel__marketing_event_list_uploads_to_contacts') }}
),

integration_events_with_contacts as (
    select
        -- IDs
        etc.hubspot_id,

        -- Strings
        e.event_attendance_status as event_status,
        e.event_label,
        null as utm_campaign,
        null as utm_medium,
        null as utm_source,
        null as utm_content,
        null as utm_term,
        'deel' as event_host,
        e.event_label as event_asset,
        null as products_of_interest,

        -- Timestamps
        e.event_attended_at as event_at,
        e.event_attended_at as created_at

    from integration_events as e
        inner join integration_events_to_contacts as etc
            on e.attendance_id = etc.attendance_id
),

manual_uploads_events_with_contacts as (
    select
        -- IDs
        etc.hubspot_id,

        -- Strings
        e.event_status,
        e.event_name as event_label,
        e.utm_campaign,
        e.utm_medium,
        e.utm_source,
        e.utm_content,
        e.utm_term,
        e.event_host,
        e.event_asset,
        e.products_of_interest,

        -- Timestamps
        e.event_at,
        -- list uploads can be created after the event, to catch these events in int_account_user_events we need to use created_at
        e.created_at
    from manual_uploads_events as e
        inner join manual_uploads_events_to_contacts as etc
            on e.list_upload_id = etc.list_upload_id
),

unioned as (
    select * from manual_uploads_events_with_contacts

    union all

    select * from integration_events_with_contacts
),

formatted as (
    select
        -- IDs
        hubspot_id,

        -- Strings
        'webinar' as event_category,
        concat('event_', event_status) as event_action,
        event_label,
        null as event_override_attribute,
        utm_campaign,
        utm_medium,
        utm_source,
        utm_content,
        utm_term,
        null as utm_place,
        event_host,
        event_asset,
        products_of_interest,

        -- Dates
        event_at::date as event_date,

        -- Timestamps
        event_at,
        created_at
    from unioned
    qualify
        row_number() over (partition by hubspot_id, event_action, event_label, event_date order by event_at asc) = 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['hubspot_id', 'event_action', 'event_label', 'event_at']) }} as unique_key,
        *
    from formatted
)

select * from final
