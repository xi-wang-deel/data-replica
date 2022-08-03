{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

select
    event_name,
    event_timestamp,
    parameter_slide_name,
    global_parameter_user_id,
    global_parameter_profile_id,
    heap_domain
from {{ ref('events') }}
where event_name = 'App - Submit - Deel Shield Pop-up - Book a call'
or (event_name = 'App - Click - Upselling - Show me' and parameter_slide_name = 'deel-premium')
order by global_parameter_user_id