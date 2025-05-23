-- fact_mobility_case_agents

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'unique_key',
    tags = ['hourly', 'mobility'],
    persist_docs={"relation": true, "columns": true}
  )
}}


with final as (
    select * from {{ ref('int_mobility_case_agents') }}
)

select * from final
