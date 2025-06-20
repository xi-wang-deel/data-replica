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

    select *
    from {{ ref('stg_deel_notifications__template_versions') }}

),

templates_base as (

    select
        templates.*,
        versions.channels
    from templates
        left join template_versions as versions
            on templates.template_id = versions.template_id

),

merged_channels_per_template as (

    select
        template_name,
        array_to_string(
            array_agg(distinct channels) within group (order by channels),
            ', '
        ) as channels_enabled,
        array_size(array_agg(distinct channels)) > 1 as is_multi_channel
    from templates_base
    where channels is not null
    group by 1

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
        owner_team
    from {{ ref('stg_deel_notifications__owners') }}

),

final as (

    select
        templates.template_id,
        templates.notification_group_id,
        templates.owner_id,
        templates.template_name,
        templates.template_description,
        notification_groups.category,
        merged_channels.channels_enabled as channels,
        templates.audiences,
        owners.owner_team,
        templates.criticality,
        templates.delivery_type,
        templates.trigger_type,
        templates.event_name,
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
