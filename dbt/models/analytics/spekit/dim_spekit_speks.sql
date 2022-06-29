{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "spekit",
    tags = ["daily", "spekit"],
) }}

select
    spek_id,
    spek_created_date,
    spek_last_edited_date,
    spek_name,
    spek_type,
    spek_topics
from
    {{ ref('spekit_speks') }}