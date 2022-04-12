{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select
    legal_entity_id,
    organization_id,
    name as legal_entity_name,
    legal_type,
    registration_number,
    vat_id,
    is_deel_shield,
    country_code,
    province,
    city
from
    {{ active_snapshot('legal_entities_snapshot') }}