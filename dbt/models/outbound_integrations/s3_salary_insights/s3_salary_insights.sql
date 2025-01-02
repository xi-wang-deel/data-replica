-- s3_salary_insights.sql
{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_salary_insights',
    tags = ['s3_unload_salary_insights']
) }}


select {{ dbt_utils.star(from=ref('stg_data_science_deel__salary_insights')) }}
from {{ ref('stg_data_science_deel__salary_insights') }}
