-- fact_deel_engine_rule_categories.sql

{{
  config(
    materialized = 'view',
    unique_key = 'rule_category_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_engine',
    tags = ['hourly']
  )
}}

with final as (
    select {{ dbt_utils.star(ref('int_deel_engine_rule_categories')) }}
    from {{ ref('int_deel_engine_rule_categories') }}
)

select *
from final
