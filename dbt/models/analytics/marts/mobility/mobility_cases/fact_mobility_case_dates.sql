-- fact_mobility_case_dates

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'case_date_id',
    tags = ['hourly', 'mobility'],
    persist_docs={"relation": true, "columns": true}
  )
}}


with final as (
    select * from {{ ref('int_mobility_case_dates') }}
)

select * from final
