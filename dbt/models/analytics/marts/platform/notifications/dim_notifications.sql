-- dim_notifications

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "platform",
    tags = ["hourly", "product", "tags"],
    unique_key = 'notification_id'
) }}

with final as (
    select
        notif.notification_id,
        notif.organization_id,
        notif.profile_id,
        notif.hris_profile_id,
        notif.title,
        notif.description,
        notif.origin_code,
        notif.action_text,
        notif.icon,
        types.code,
        types.deel_team,
        notif.seen_at is not null as is_read,
        notif.seen_at,
        notif.created_at,
        notif.updated_at

    from
        {{ ref('stg_deel_public__notifications') }} as notif
        left join {{ ref('stg_deel_public__notification_types') }} as types
            on notif.notification_type_id = types.notification_type_id
)

select *
from
    final
