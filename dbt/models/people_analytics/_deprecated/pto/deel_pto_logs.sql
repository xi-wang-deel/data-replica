-- deel_pto_logs.sql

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
    select * rename employee_deel_email as worker_deel_email
    from {{ ref('int_deel_engage_pto_pto_logs') }}
)

select *
from final
