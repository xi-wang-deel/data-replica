-- s3_last_month_active_contracts.sql
{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_salary_insights',
    tags = ['s3_unload_salary_insights']
) }}


select {{ dbt_utils.star(from=source('dbt_machine_learning', 'last_month_active_contracts')) }}
from {{ source('dbt_machine_learning', 'last_month_active_contracts') }}
