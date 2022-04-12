{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "fintech",
    tags = ["hourly", "fintech"]
) }}

select 
    cb.card_balance_id,
    cu.contractor_id,
    cb.balance,
    cb.holder,
    cb.created_at
from 
    {{ active_snapshot('card_balance_snapshot') }} cb
    join {{ active_snapshot('card_user_snapshot') }} cu
        on cu.card_user_id = cb.card_user_id
