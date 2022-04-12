{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select
    address_id,
    country,
    zip_code,
    address1,
    address2,
    city,
    state

from {{ active_snapshot('card_addresses_snapshot') }}