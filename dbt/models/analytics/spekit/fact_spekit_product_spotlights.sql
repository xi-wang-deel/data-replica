{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "spekit",
    tags = ["daily", "spekit"],
) }}

select
    unique_id,
    user_id,
    spotlight_id,
    total_views,
    total_snoozes,
    total_engagements,
    last_viewed_date,
    last_snoozed_date,
    last_engaged_date
from
    {{ ref('spekit_product_spotlights') }}