-- rpt_reconciliation_metric.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['daily']
) }}


select
    reconciliation_percentage,
    false_positive_percentage,
    balance_percentage,
    north_star,
    date
from {{ ref('reconciliation_metric_snapshot') }}
where dbt_valid_to is null
