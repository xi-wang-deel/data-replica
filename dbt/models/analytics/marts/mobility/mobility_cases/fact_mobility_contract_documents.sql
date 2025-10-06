-- fact_mobility_contract_documents

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'file_export_id',
    tags = ['hourly', 'mobility']
  )
}}


with final as (
    select * from {{ ref('int_mobility_contract_documents') }}
)

select * from final
