-- dim_notification_templates

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'notifications',
    tags = ['bi_daily']
) }}

with final as (

    select
        template_id,
        template_version_id,
        notification_group_id,
        owner_id,
        owner_slack_group_id,

        template_name,
        template_description,
        template_title,
        email_subject,
        template_status,
        template_category,
        channels,
        audiences,
        owner_team,
        owner_slack_team,
        criticality,
        delivery_type,
        trigger_type,
        event_name,
        in_app_cta_link,
        in_app_message,

        is_actionable,
        is_multi_channel,
        is_mandatory,
        is_digestible,
        has_sensitive_information,

        version_created_at,
        version_updated_at,
        template_created_at
    from {{ ref('int_notification_template_versions') }}
    where is_current_version = true
    qualify row_number() over (  -- additional guard against multiple trues
        partition by template_id
        order by version_created_at desc
    ) = 1

)

select *
from final
