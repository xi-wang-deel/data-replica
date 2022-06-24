{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

select id,
       profile_id,
       contract_id,
       organization_id,
       creator_id,
       tag_assigned_at,
       tag_id,
       tag_name,
       tag_description,
       tag_created_at
from {{ ref('product_admin_tags') }}