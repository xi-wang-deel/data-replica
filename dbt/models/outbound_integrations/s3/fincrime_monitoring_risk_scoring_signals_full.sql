-- fincrime_monitoring_risk_scoring_signals_full.sql

{{
    config(
    materialized = 'table',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_unload',
    tags = ['s3_unload_daily']
    )
}}

select
        rule_id,
        nullif(type, '') as type,
        nullif(logical_group, '') as logical_group,
        nullif(variable_name, '') as variable_name,
        nullif(rule, '') as rule,
        is_active,
        created_at,
        updated_at,
        nullif(monitoring_key, '') as monitoring_key
from {{ ref('fincrime_monitoring_risk_scoring_signals') }}
