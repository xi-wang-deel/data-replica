-- int_notification_template_versions

{{ config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

with templates as (

    select *
    from {{ ref('stg_deel_notifications__templates') }}

),

versions as (

    select
        template_id,
        template_version_id,
        channels,
        template_title,
        email_subject,
        in_app_cta_link,
        in_app_message,
        version_status,
        is_current_version,
        version_number,
        version_created_at,
        version_updated_at
    from {{ ref('stg_deel_notifications__template_versions') }}

),

notification_groups as (

    select
        notification_group_id,
        notification_group_title as template_category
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
        versions.template_id,
        versions.template_version_id,
        templates.notification_group_id,
        templates.owner_id,

        templates.template_name,
        templates.template_status,
        templates.template_description,
        versions.template_title,
        versions.email_subject,
        notification_groups.template_category,
        versions.channels,
        templates.audiences,
        owners.owner_team,
        owners.owner_slack_group_id,
        owners.owner_slack_team,
        templates.criticality,
        templates.delivery_type,
        templates.trigger_type,
        templates.event_name,
        versions.in_app_cta_link,
        versions.in_app_message,
        versions.version_status,

        versions.version_number,

        versions.is_current_version,
        templates.is_actionable,
        templates.is_digestible,
        (array_size(split(versions.channels, ',')) > 1) as is_multi_channel,
        templates.is_mandatory,
        templates.has_sensitive_information,

        versions.version_created_at,
        versions.version_updated_at,
        templates.template_created_at
    from versions
        inner join templates
            on versions.template_id = templates.template_id
        left join notification_groups
            on templates.notification_group_id = notification_groups.notification_group_id
        left join owners
            on templates.owner_id = owners.owner_id

)

select *
from final
