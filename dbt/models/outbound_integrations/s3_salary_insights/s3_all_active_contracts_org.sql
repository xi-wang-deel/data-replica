-- s3_all_active_contracts_org.sql
{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_salary_insights',
    tags = ['s3_unload_salary_insights']
) }}


select {{ dbt_utils.star(from=source('dbt_machine_learning', 'all_active_contracts_org')) }}
from {{ source('dbt_machine_learning', 'all_active_contracts_org') }}
