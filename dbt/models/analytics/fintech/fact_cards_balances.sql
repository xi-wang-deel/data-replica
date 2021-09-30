{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "fintech",
    tags = ["fintech"]
)}}

select 
    id as cards_balances_id,
    contractor_id,
    balance,
    holder,
    created_at
from {{ ref('cards_balances') }}
