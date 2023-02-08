{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'internal_metrics',
    tags = ['daily']
) }}

select *
from {{ ref('stg_dbt_artifacts__snapshot_executions') }}
