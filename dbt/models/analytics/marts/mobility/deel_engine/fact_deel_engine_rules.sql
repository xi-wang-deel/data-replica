-- fact_deel_engine_rules.sql

{{
  config(
    materialized = 'table',
    unique_key = 'rule_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_engine',
    tags = ['hourly'],
  )
}}

with final as (
    select
        -- IDs
        rules.rule_id,
        rules.rule_type_id,
        rules.last_updated_by_id,
        -- Strings
        rules.rule_name,
        rules.rule_type,
        rules.code,
        rules.country_code,
        rules.currency,
        rules.status,
        lup.email as last_rule_updated_by_email,
        -- Numerics
        rules.version,
        -- Booleans
        rules.is_latest_version,
        rules.is_migrated_to_engine,
        -- Timestamps
        rules.created_at,
        rules.updated_at,
        rules.activated_at,
        rules.archived_at,
        rules.effective_at,
        -- Semi-structured data
        rules.user_types,
        rules.region_codes,
        rules.notes

    from {{ ref('int_deel_engine_rules') }} as rules
        left join {{ ref('int_profile') }} as lup
            on rules.last_updated_by_id = lup.profile_id
)

select *
from final
