{{
  config(
    materialized = 'table',
    unique_key = 'unique_record_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['hourly']
  )
}}

select *
from {{ ref('fact_csat_typeform') }}