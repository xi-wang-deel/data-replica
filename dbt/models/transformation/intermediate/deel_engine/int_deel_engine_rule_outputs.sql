-- int_deel_engine_rule_outputs.sql

{{
  config(
    materialized = 'table',
    unique_key = 'rule_output_id',
    schema = 'deel_engine',
    tags = ['hourly']
  )
}}

with rule_outputs as (
    select
        rule_output_id,
        definition_id,
        rule_id,
        rule_output_value,
        created_at,
        updated_at
    from {{ ref('stg_deel_engine__rule_outputs') }}
),

rule_output_definitions as (
    select
        rule_output_definition_id,
        type_id,
        rule_output_definition_name,
        rule_output_definition_label,
        is_required,
        is_currency,
        is_overridable
    from {{ ref('stg_deel_engine__rule_output_definitions') }}
),

final as (
    select
        -- IDs
        ro.rule_output_id,
        ro.definition_id,
        ro.rule_id,
        rod.type_id,

        -- Strings
        ro.rule_output_value,
        rod.rule_output_definition_name,
        rod.rule_output_definition_label,

        -- Numerics

        -- Booleans
        rod.is_required,
        rod.is_currency,
        rod.is_overridable,

        -- Timestamps
        ro.created_at as rule_output_created_at,
        ro.updated_at as rule_output_updated_at

        -- Semi-structured data

    from rule_outputs as ro
        left join rule_output_definitions as rod
            on ro.definition_id = rod.rule_output_definition_id
)

select *
from final
