{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "spekit",
    tags = ["daily", "spekit"],
) }}

select
    reaction_id,
    reaction_date,
    user_id,
    spek_id,
    reaction
from
    {{ ref('spekit_product_reactions') }}