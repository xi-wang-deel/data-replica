-- int_hubspot_marketing_events

{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with events as (
    select * from {{ ref('stg_hubspot_deel__marketing_event_list_uploads') }}
    -- Filter out dirty events from the future, so that they don't throw off max(event_at) in the next step
    where event_at::date <= current_date
),

events_to_contacts as (
    select * from {{ ref('stg_hubspot_deel__marketing_event_list_uploads_to_contacts') }}
),

events_with_contacts as (
    select
        e.*,
        atc.hubspot_id
    from events as e
        inner join events_to_contacts as atc
            on e.list_upload_id = atc.list_upload_id
),

signups as (
    select
        -- IDs
        hubspot_id,

        -- Strings
        'signup_completed' as event_action,
        conversion_type as event_category,
        null as event_engagement_level,
        null as event_label,
        null as event_override_attribute,
        utm_campaign,
        utm_medium,
        utm_source,
        utm_content,
        utm_term,
        null as event_host,
        null as event_asset,
        products_of_interest,

        -- Timestamps
        event_at,
        -- list uploads can be created after the event, to catch these events in int_account_user_events we need to use created_at
        created_at
    from events_with_contacts
    where conversion_type in ('self_sign_up', 'in_app')
    -- dedup same events happening on the same day
    qualify row_number() over (
        partition by hubspot_id, event_at::date, event_category order by event_at desc
    ) = 1
),

attendances as (
    select
        -- IDs
        hubspot_id,

        -- Strings
        concat('event_', event_status) as event_action,
        event_type as event_category,
        -- Set engagement level based on event status and type
        case
            when event_status = 'registered' then null
            when event_type = 'partner_webinar' then null
            else coalesce(engagement_level, 'attended_event')
        end as event_engagement_level,
        event_name as event_label,
        event_engagement_level as event_override_attribute,
        utm_campaign,
        utm_medium,
        utm_source,
        utm_content,
        utm_term,
        case when event_type like 'partner%' then 'partner' else 'deel' end as event_host,
        event_name as event_asset,
        products_of_interest,

        -- Timestamps
        event_at,
        -- list uploads can be created after the event, to catch these events in int_account_user_events we need to use created_at
        created_at
    from events_with_contacts
    where
        event_type in
        ('deel_hosted_event', 'partner_hosted_event', 'tradeshow', 'partner_tradeshow', 'partner_sponsored_event', 'partner_webinar', 'abm_campaign')
        and event_status in ('registered', 'attended')
    -- dedup same events happening on the same day
    qualify row_number() over (
        partition by hubspot_id, event_at, event_action, event_category order by created_at desc
    ) = 1
),

downloads as (
    select
        -- IDs
        hubspot_id,

        -- Strings
        'content_downloaded' as event_action,
        'partner_contributed' as event_category,
        null as event_engagement_level,
        event_name as event_label,
        null as event_override_attribute,
        utm_campaign,
        utm_medium,
        utm_source,
        utm_content,
        utm_term,
        'partner' as event_host,
        event_name as event_asset,
        products_of_interest,

        -- Timestamps
        event_at,
        -- list uploads can be created after the event, to catch these events in int_account_user_events we need to use created_at
        created_at
    from events_with_contacts
    where
        event_type = 'partner_contributed_content'
),

unioned as (
    select * from signups

    union all

    select * from attendances

    union all

    select * from downloads
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['hubspot_id', 'event_action', 'event_category', 'event_engagement_level', 'event_at']
        ) }} as unique_key,
        *,
        event_at::date as event_date
    from unioned
)

select * from final
