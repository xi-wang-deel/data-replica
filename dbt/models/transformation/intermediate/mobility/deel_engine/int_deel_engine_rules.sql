-- int_deel_engine_rules.sql

{{
  config(
    materialized = 'table',
    unique_key = 'rule_id',
    schema = 'mobility',
    tags = ['hourly']
  )
}}

with rules as (
    select *
    from {{ ref('stg_deel_engine__rules') }}
),

rule_types as (
    select *
    from {{ ref('stg_deel_engine__rule_types') }}
),

final as (
    select
        -- IDs
        rules.rule_id,
        rule_types.rule_type_id,
        rules.last_updated_by_id,
        -- Strings
        rules.rule_name,
        rule_types.rule_type,
        rule_types.code,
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

    from rules
        left join rule_types
            on rules.type_id = rule_types.rule_type_id
        left join {{ ref('int_profile') }} as lup
            on rules.last_updated_by_id = lup.profile_id
)

select *
from final
