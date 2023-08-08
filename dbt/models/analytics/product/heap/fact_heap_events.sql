{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

select
    e.*,
    u.parameter_ab_coverage_picker,
    u.parameter_ab_premium_pricing,
    u.heap_join_date
from {{ ref('events') }} as e
    left join {{ ref('users') }} as u
        on e.heap_user_id = u.heap_user_id
