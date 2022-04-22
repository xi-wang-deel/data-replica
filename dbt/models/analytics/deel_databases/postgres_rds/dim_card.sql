{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select 
    card_id,
    card_user_id,
    created_at,
    type,
    external_card_id,
    is_blocked,
    is_active,
    delivery_address_id
from {{ active_snapshot('cards_snapshot') }}
