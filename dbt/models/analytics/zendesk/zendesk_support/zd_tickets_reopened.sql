{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select
    ticket_id,
    count(*) as reopened
from {{ ref('zd_tickets_field_history') }}
where was_reopened = true
group by 1
having reopened > 0
order by 2 desc
