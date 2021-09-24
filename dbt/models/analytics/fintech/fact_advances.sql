{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "fintech",
    tags = ["fintech"]
)}}

select 
    id as advance_id, 
    contract_id,
    contractor_id,
    created_at,
    pending_at,
    updated_at,
    agreed_at,
    approved_at, 
    settled_at,
    declined_at,
    status,
    due_date,
    advance_amount,
    discount_amount,
    discount_rate,
    purchased_amount
from {{ ref('public_advances') }}
