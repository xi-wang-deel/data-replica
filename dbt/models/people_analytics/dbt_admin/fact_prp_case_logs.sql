-- fact_prp_case_logs

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'dbt_admin',
    tags = ['people']
  )
}}

with final as (
    select * exclude (_fivetran_synced, _row)
    from {{ ref('stg_deel__prp_case_logs') }}
)

select *
from final
