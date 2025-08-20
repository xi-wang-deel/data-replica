-- int_notification_templates

{{ config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

with templates as (  -- push and in-app templates

    select *
    from {{ ref('stg_deel_notifications__templates') }}

),

template_versions as (

    select
        template_id,
        channels,
        template_title,
        email_subject,
        in_app_cta_link,
        in_app_message
    from {{ ref('stg_deel_notifications__template_versions') }}
    where is_enabled = true

),

templates_base as (

    select
        templates.*,
        versions.channels,
        versions.template_title,
        versions.email_subject,
        versions.in_app_cta_link,
        versions.in_app_message
    from templates
        left join template_versions as versions
            on templates.template_id = versions.template_id

),

merged_channels_per_template as (

    select
        template_name,
        channels,
        array_size(split(channels, ',')) > 1 as is_multi_channel
    from templates_base
    where channels is not null
    group by 1, 2

),

notification_groups as (

    select
        notification_group_id,
        notification_group_title as category,
        is_in_daily_digest
    from {{ ref('stg_deel_public__notification_groups') }}

),

owners as (

    select
        owner_id,
        owner_team,
        owner_slack_group_id,
        owner_slack_team
    from {{ ref('stg_deel_notifications__owners') }}

),

final as (

    select
        templates.template_id,
        templates.notification_group_id,
        templates.owner_id,
        templates.template_name,
        templates.template_description,
        templates.template_title,
        templates.email_subject,
        templates.template_status,
        notification_groups.category,
        merged_channels.channels,
        templates.audiences,
        owners.owner_team,
        owners.owner_slack_group_id,
        owners.owner_slack_team,
        templates.criticality,
        templates.delivery_type,
        templates.trigger_type,
        templates.event_name,
        templates.in_app_cta_link,
        templates.in_app_message,
        templates.is_actionable,
        merged_channels.is_multi_channel,
        coalesce(notification_groups.is_in_daily_digest, false) as is_in_daily_digest,
        templates.is_mandatory,
        templates.has_sensitive_information,
        templates.created_at,
        templates.updated_at
    from templates_base as templates
        left join merged_channels_per_template as merged_channels
            on templates.template_name = merged_channels.template_name
        left join notification_groups
            on templates.notification_group_id = notification_groups.notification_group_id
        left join owners
            on templates.owner_id = owners.owner_id

)

select *
from final
