-- dim_compensation_ranges

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['people']
  )
}}

with final as (
    select * exclude (_fivetran_synced, _row)
    from {{ ref('stg_deel__compensation_ranges') }}
)

select *
from final
