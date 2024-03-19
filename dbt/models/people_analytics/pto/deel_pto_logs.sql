-- deel_pto_logs.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'deel_pto',
    tags = ['people'],
    )
}}

with final as (
    select *
    from {{ ref('int_deel_engage_pto_pto_logs') }}
)

select *
from final
