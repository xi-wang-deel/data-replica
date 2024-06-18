-- s3_salary_quarterly_trends.sql
{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_salary_insights',
    tags = ['s3_unload_salary_insights']
) }}


select {{ dbt_utils.star(from=source('dbt_machine_learning', 'salary_quarterly_trends')) }}
from {{ source('dbt_machine_learning', 'salary_quarterly_trends') }}
