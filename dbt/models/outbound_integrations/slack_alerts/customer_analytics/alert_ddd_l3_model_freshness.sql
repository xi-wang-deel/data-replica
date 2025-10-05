-- alert_ddd_l3_model_freshness.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with alert_base as (
    select
        name as table_name,
        qualified_name,
        target_lag_sec,
        timestampdiff(second, latest_data_timestamp, current_timestamp) as freshness_seconds,
        freshness_seconds - target_lag_sec as seconds_over_target,
        last_completed_refresh_state

    from table(customer_analytics_reporting.information_schema.dynamic_tables())
    where
        database_name = 'CUSTOMER_ANALYTICS_REPORTING'
        and (name ilike 'FACT%' or name ilike 'DIM%')
        and name not in ('FACT_WORKER_CHANGE_LOGS_SOURCE', 'FACT_WORKER_CONTRACT_DAILY_SOURCE')
        and freshness_seconds > (target_lag_sec + 1200)
)

select *
from alert_base
