-- int_email_templates.sql

{{ config(
    materialized = 'table',
    schema = 'platform',
    tags = ['daily', 'emails'],
    enabled = false
) }}

with final as (

    select
        templates.email_template_id as template_id,
        aws.sendgrid_template_id,
        templates.notification_group_id,

        templates.template_name,
        templates.description as subject,
        templates.description,
        notification_groups.notification_group_title as category,
        templates.audience,
        templates.owner_team,
        templates.criticality,
        templates.event_name,
        templates.delete_reason,

        templates.is_template_disabled,
        templates.is_actionable,
        templates.is_mandatory,
        templates.has_sensitive_information,

        templates.created_at,
        templates.updated_at,
        templates.deleted_at

    from {{ ref('stg_deel_public__email_templates') }} as templates
        left join {{ ref('stg_aws_email_templates') }} as aws
            on templates.template_name = aws.template_name
        left join {{ ref('stg_deel_public__notification_groups') }} as notification_groups
            on templates.notification_group_id = notification_groups.notification_group_id

)

select *
from final
