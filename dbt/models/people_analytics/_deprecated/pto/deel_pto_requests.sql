-- deel_pto_requests.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'deel_pto',
    tags = ['people'],
    enabled = false
    )
}}

with final as (
    select *
    from {{ ref('int_deel_engage_pto_requests') }}
)

select *
from final
