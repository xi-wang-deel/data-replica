{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select
    t.requester_id as id,
    count(case when t.status = 'open' then 1 end) as count_open_tickets,
    count(case when t.status = 'solved' or t.status = 'closed' then 1 end) as count_solved_tickets
from
    {{ ref('zd_tickets') }} as t
group by 1
