-- dim_compensation_data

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
    from {{ ref('stg_deel__compensation_data') }}
)

select *
from final
