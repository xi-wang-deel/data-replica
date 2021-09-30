{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform"]
)}}

select 
       id,
       created_at,
       type,
       external_id,
       is_blocked,
       is_active
from {{ ref('cards_cards') }}
