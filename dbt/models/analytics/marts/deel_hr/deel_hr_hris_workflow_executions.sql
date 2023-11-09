-- deel_hr_hris_workflow_executions.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'hourly']
    )
}}

select *
from {{ ref('stg_deel_public__hris_workflow_histories') }}
