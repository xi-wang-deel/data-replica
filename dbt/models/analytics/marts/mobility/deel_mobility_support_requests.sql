-- deel_mobility_support_requests.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'id',
    tags = ['hourly']
  )
}}



select *
from {{ ref('stg_deel_mobility__support_requests') }}
