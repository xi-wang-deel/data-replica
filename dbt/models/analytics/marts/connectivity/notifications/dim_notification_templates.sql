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
        notification_group_id,
        owner_id,
        template_name,
        template_description,
        category,
        channels,
        audiences,
        owner_team,
        criticality,
        delivery_type,
        trigger_type,
        event_name,
        is_actionable,
        is_multi_channel,
        is_in_daily_digest,
        is_mandatory,
        has_sensitive_information,
        created_at,
        updated_at
    from {{ ref('int_notification_templates') }}

)

select *
from final
