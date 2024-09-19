{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "platform",
    tags = ["hourly", "transform"]
) }}

select *
from {{ ref('stg_deel_public__user_devices') }}
