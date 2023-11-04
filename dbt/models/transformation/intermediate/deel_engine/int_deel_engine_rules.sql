-- int_deel_engine_rules.sql

{{
  config(
    materialized = 'table',
    unique_key = 'rule_id',
    schema = 'deel_engine',
    tags = ['hourly']
  )
}}

with rules as (
    select

        -- IDs
        rule_id,
        type_id,
        last_updated_by_id,
        -- Strings
        rule_name,
        country_code,
        currency,
        status,
        -- Timestamps
        created_at,
        updated_at,
        -- Semi-structured data
        user_types,
        region_codes,
        notes

    from {{ ref('stg_deel_engine__rules') }}
),

rule_types as (
    select

        -- IDs
        rule_type_id,
        -- Strings
        rule_type,
        code,
        -- Timestamps
        created_at,
        updated_at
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
        -- Timestamps
        rules.created_at,
        rules.updated_at,
        -- Semi-structured data
        rules.user_types,
        rules.region_codes,
        rules.notes

    from rules
        left join rule_types
            on rules.type_id = rule_types.rule_type_id
)

select *
from final
