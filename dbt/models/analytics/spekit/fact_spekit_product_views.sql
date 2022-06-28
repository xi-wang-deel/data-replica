{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "spekit",
    tags = ["daily"],
) }}

select
    view_id,
    view_date,
    user_id,
    spek_id
from
    {{ ref('spekit_product_views') }}