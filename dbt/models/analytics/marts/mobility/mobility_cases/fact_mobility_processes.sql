-- fact_mobility_processes

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'process_id',
    tags = ['hourly', 'mobility'],
    persist_docs={"relation": true, "columns": true}
  )
}}

with final as (
    select *
    from {{ ref('int_mobility_processes') }}
)

select * from final
