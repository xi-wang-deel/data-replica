{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

select
    review_id,
    product,
    additional_info['contractId']::string as contract_oid,
    additional_info['clientId']::string as client_id,
    profile_id,
    rating,
    action,
    category,
    message,
    message_category,
    team_name,
    open_replay_session_id,
    created_at,
    updated_at
from {{ active_snapshot('product_reviews_snapshot') }}
