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

push_and_inapp_templates as (

    select
        templates.template_id,
        templates.notification_group_id,
        templates.owner_id,
        templates.template_name,
        templates.template_description,
        versions.channels,
        templates.audiences,
        null as owner_team,
        templates.criticality,
        templates.delivery_type,
        templates.trigger_type,
        templates.event_name,
        templates.is_actionable,
        templates.is_mandatory,
        templates.has_sensitive_information,
        templates.created_at,
        templates.updated_at
    from templates
        left join template_versions as versions
            on templates.template_id = versions.template_id

),

email_templates as (

    select
        {{ dbt_utils.generate_surrogate_key(['email_template_id', 'template_name']) }} as template_id,
        notification_group_id,
        owner_id,
        template_name,
        description as template_description,
        'email' as channels,
        audiences,
        owner_team,
        criticality,
        null as delivery_type,
        null as trigger_type,
        event_name,
        is_actionable,
        is_mandatory,
        has_sensitive_information,
        created_at,
        updated_at
    from {{ ref('stg_deel_public__email_templates') }}

),

combined as (

    select * from push_and_inapp_templates
    union all
    select * from email_templates

),

merged_channels_per_template as (

    select
        template_name,
        array_to_string(
            array_agg(distinct channels) within group (order by channels),
            ', '
        ) as channels_enabled,
        array_size(array_agg(distinct channels)) > 1 as is_multi_channel
    from combined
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
        combined.template_id,
        combined.notification_group_id,
        combined.owner_id,
        combined.template_name,
        combined.template_description,
        notification_groups.category,
        merged_channels.channels_enabled as channels,
        combined.audiences,
        coalesce(owners.owner_team, combined.owner_team) as owner_team,  -- Use owner_team from owners if available, otherwise use from combined
        combined.criticality,
        combined.delivery_type,
        combined.trigger_type,
        combined.event_name,
        combined.is_actionable,
        merged_channels.is_multi_channel,
        coalesce(notification_groups.is_in_daily_digest, false) as is_in_daily_digest,
        combined.is_mandatory,
        combined.has_sensitive_information,
        combined.created_at,
        combined.updated_at
    from combined
        left join merged_channels_per_template as merged_channels
            on combined.template_name = merged_channels.template_name
        left join notification_groups
            on combined.notification_group_id = notification_groups.notification_group_id
        left join owners
            on combined.owner_id = owners.owner_id

)

select *
from final
