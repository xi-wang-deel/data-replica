{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "fintech",
    tags = ["fintech", "hourly"]
) }}

select 
    card_id,
    card_user_id,
    created_at,
    type,
    external_card_id,
    logo_id,
    is_blocked,
    is_active,
    delivery_address_id
from {{ active_snapshot('cards_snapshot') }}
