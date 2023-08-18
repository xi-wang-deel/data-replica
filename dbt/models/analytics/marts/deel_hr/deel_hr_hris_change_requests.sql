-- deel_hr_hris_change_requests.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'daily']
    )
}}

select *
from {{ ref('stg_deel_public__hris_change_request_fields') }}
