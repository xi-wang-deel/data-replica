{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

select
    review_id,
    product,
    additional_info['contractId']::string as contract_iod,
    profile_id,
    rating,
    action,
    category,
    message,
    created_at,
    updated_at
from {{ active_snapshot('product_reviews_snapshot') }}