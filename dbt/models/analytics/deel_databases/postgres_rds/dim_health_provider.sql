{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select 
    health_provider_id,
    name,
    currency,
    type,
    ending_rule,
    days_to_cancel,
    employee_editing_message,
    pricing_info_link,
    home_page_url,
    client_info_banner,
    is_fixed_price,
    is_unisure,
    created_at,
    updated_at
from {{ active_snapshot('health_providers_snapshot') }}
