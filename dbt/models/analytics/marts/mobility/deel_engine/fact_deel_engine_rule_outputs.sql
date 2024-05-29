-- fact_deel_engine_rule_outputs.sql

{{
  config(
    materialized = 'table',
    unique_key = 'rule_output_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_engine',
    tags = ['hourly'],
  )
}}

with final as (
    select
        -- IDs
        rule_output_id,
        definition_id,
        rule_id,
        type_id,

        -- Strings
        rule_output_value,
        rule_output_definition_name,
        rule_output_definition_label,

        -- Numerics

        -- Booleans
        is_required,
        is_currency,
        is_overridable,

        -- Timestamps
        rule_output_created_at,
        rule_output_updated_at

        -- Strings
        -- Numerics
        -- Booleans
        -- Timestamps
        -- Semi-structured data

    from {{ ref('int_deel_engine_rule_outputs') }}
)

select *
from final
