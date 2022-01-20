{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select
    t.ticket_id,
    t.field_name,
    t.updated,
    t.value,
    t.user_id,
    ur.name as user_name,
    ur.role as user_role
from {{ source('zendesk_support', 'ticket_field_history') }} t
    left join {{ source('zendesk_support', 'user') }} as ur
            on t.user_id = ur.id
