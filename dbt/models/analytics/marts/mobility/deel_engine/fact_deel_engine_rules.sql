-- fact_deel_engine_rules.sql

{{
  config(
    materialized = 'view',
    unique_key = 'rule_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_engine',
    tags = ['hourly'],
  )
}}

with final as (
    select
        -- IDs
        rule_id,
        rule_type_id,
        last_updated_by_id,
        -- Strings
        rule_name,
        rule_type,
        code,
        country_code,
        currency,
        status,
        last_rule_updated_by_email,
        -- Numerics
        version,
        -- Booleans
        is_latest_version,
        is_migrated_to_engine,
        -- Timestamps
        created_at,
        updated_at,
        activated_at,
        archived_at,
        effective_at,
        -- Semi-structured data
        user_types,
        region_codes,
        notes

    from {{ ref('int_deel_engine_rules') }}
)

select *
from final
