{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform"]
) }}

select
    team_id,
    company_id,
    organization_id,
    owner_id,
    name,
    company,
    country,
    pic_url,
    deel_fee_percent,
    invoicereviewdays,
    is_auto_pay_enabled,
    is_deel_shield,
    created_at,
    updated_at
from {{ active_snapshot('teams_snapshot') }}