{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

select
    background_check_account_id,
    organization_id,
    creator_id,
    reason,
    status,
    provider_status,
    created_at,
    updated_at,
    deleted_at
from {{ active_snapshot('background_check_accounts_snapshot') }}