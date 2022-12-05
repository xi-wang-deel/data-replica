{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select
    ticket_id,
    count(created) as number_of_comments,
    count(case when public = true and body ilike any('%employee%', '%experience%') then 1 end) as number_of_ex_comments
from
{{ ref('zd_tickets_comment') }}
group by 1
order by 2 asc
