-- dim_email_notification_settings

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "platform",
    tags = ["hourly", "product", "tags"],
    unique_key = 'email_preferences_id'
) }}

with final as (
    select
        prefer.email_preferences_id,
        prefer.profile_id,
        prefer.organization_id,
        prefer.notification_format,
        groups.description as group_template_description,
        groups.permission as group_template_permission,
        groups.title as group_template_title,
        coalesce(settings.daily_digest_hour, 17) as daily_digest_hour,
        groups.is_hidden as is_group_template_hidden,
        prefer.is_opt_out,
        prefer.created_at,
        prefer.updated_at,
        prefer.deleted_at

    from
        {{ ref('stg_deel_public__email_preferences') }} as prefer
        left join {{ ref('stg_deel_public__notification_settings') }} as settings
            on
                prefer.organization_id = settings.organization_id
                and prefer.profile_id = settings.profile_id
        left join {{ ref('stg_deel_public__email_template_groups') }} as groups
            on prefer.email_template_group_id = groups.email_template_group_id
)

select *
from
    final
