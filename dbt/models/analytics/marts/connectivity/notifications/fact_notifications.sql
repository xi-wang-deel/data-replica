-- fact_notifications

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'notifications',
    tags = ['bi_daily']
) }}

with notifications as ( -- base notification records

    select
        notification_id,
        template_version_id,
        profile_id,
        organization_id,
        recipient_email,
        channel,
        is_recipient_deel,
        notification_scheduled_at,
        notification_sent_at,
        notification_created_at,
        notification_updated_at
    from {{ ref('stg_deel_notifications__notifications') }}
    where
        notification_created_at::date >= '2025-09-04'  -- events available from
        and notification_sent_at is not null -- include only sent

),

events as ( -- first-occurrence timestamps per event type

    select
        notification_id,
        min(case when event_name = 'send' then event_at end) as sent_at,
        min(case when event_name = 'accept' then event_at end) as accepted_at,
        min(case when event_name = 'delivery' then event_at end) as delivered_at,
        min(case when event_name = 'open' then event_at end) as opened_at,
        min(case when event_name = 'click' then event_at end) as clicked_at,
        min(case when event_name = 'bounce' then event_at end) as bounced_at,
        min(case when event_name = 'complaint' then event_at end) as complained_at
    from {{ ref('stg_deel_notifications__notification_events') }}
    group by 1

),

template_versions as (

    select *
    from {{ ref('int_notification_template_versions') }}

),

current_templates as ( -- latest template version per template

    select *
    from template_versions
    where is_current_version = true
    qualify row_number() over (  -- additional guard against multiple trues
        partition by template_id
        order by version_created_at desc
    ) = 1

),

final as (

    select
        -- IDs
        notifications.notification_id,
        notifications.template_version_id,
        notifications.profile_id,
        notifications.organization_id,
        current_templates.owner_slack_group_id,

        -- notification fields
        notifications.channel,
        notifications.recipient_email,
        notifications.is_recipient_deel,

        -- template attributes
        current_templates.template_name,
        current_templates.template_status,
        current_templates.template_description,
        current_templates.template_title,
        current_templates.email_subject,
        current_templates.template_category,
        current_templates.audiences,
        current_templates.owner_team,
        current_templates.owner_slack_team,
        current_templates.criticality,
        current_templates.delivery_type,
        current_templates.trigger_type,
        current_templates.event_name,
        current_templates.in_app_cta_link,
        current_templates.in_app_message,

        current_templates.is_multi_channel,
        current_templates.is_mandatory,
        current_templates.is_actionable,
        current_templates.is_digestible,
        current_templates.has_sensitive_information,

        -- event flags
        (events.accepted_at is not null) as is_accepted,
        (events.delivered_at is not null) as is_delivered,
        (events.opened_at is not null) as is_opened,
        (events.clicked_at is not null) as is_clicked,
        (events.bounced_at is not null) as is_bounced,
        (events.complained_at is not null) as is_complained,

        -- event timestamps

        -- if missing send event, use notification_sent_at
        coalesce(events.sent_at, notifications.notification_sent_at) as sent_at,
        events.accepted_at,
        events.delivered_at,
        events.opened_at,
        events.clicked_at,
        events.bounced_at,
        events.complained_at,

        notifications.notification_created_at,
        notifications.notification_updated_at
    from notifications
        left join events on notifications.notification_id = events.notification_id
        left join template_versions on notifications.template_version_id = template_versions.template_version_id -- exact version
        left join current_templates on template_versions.template_id = current_templates.template_id -- latest attributes

)

select *
from final
