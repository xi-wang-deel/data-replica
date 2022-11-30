{{
  config(
    materialized = 'table',
    unique_key = 'pts_contracts_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['hourly']
  )
}}

select *
from {{ ref('int_pts_contracts') }}