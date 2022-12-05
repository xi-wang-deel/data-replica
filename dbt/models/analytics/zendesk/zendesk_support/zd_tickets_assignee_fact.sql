{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select
    assignee_id,
    count(*) as lifetime_tickets,
    min(created_at) as first_ticket,
    max(created_at) as latest_ticket,
    1.0 * count(*) / nullif(datediff(day, min(created_at), current_date), 0) as avg_tickets_per_day
from
    {{ ref('zd_tickets') }}
group by 1
