-- fact_deel_engine_rules.sql

{{
  config(
    materialized = 'table',
    unique_key = 'rule_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_engine',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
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
        -- Timestamps
        created_at,
        updated_at,
        -- Semi-structured data
        user_types,
        region_codes,
        notes

    from {{ ref('int_deel_engine_rules') }}
)

select *
from final
