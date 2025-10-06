{{ config(
    materialized = "incremental",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["daily", "heap"],
    enabled = false
) }}

select
    time::date as date_day,
    event_table_name,
    count(distinct event_id) as count_distinct_events
from
    {{ source('heap','all_events') }}
group by 1,2
