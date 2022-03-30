{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select
    t.tag,
    t.tagged,
    t.ticket_id,
    t.user_id,
    t.updated,
    ur.name as tagger_name
from {{ source('zendesk_support', 'ticket_tag_history') }} as t
    left join {{ source('zendesk_support', 'user') }} as ur
                on t.user_id = ur.id
