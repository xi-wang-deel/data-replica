{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select
    gm.id,
    gm.group_id,
    g.name as group_name,
    gm.user_id
from {{ source('zendesk_support', 'group_member') }} as gm
left join raw.zendesk_support."GROUP" as g
        on gm.group_id = g.id
where gm._fivetran_deleted = False
