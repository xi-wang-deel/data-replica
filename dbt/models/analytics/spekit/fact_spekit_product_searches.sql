{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "spekit",
    tags = ["daily", "spekit"],
) }}

select
    search_id,
    search_date,
    user_id,
    keywords
from
    {{ ref('spekit_product_searches') }}