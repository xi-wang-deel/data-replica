{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['daily']
  )
}}

select *
from {{ ref('int_timetoreply') }}
