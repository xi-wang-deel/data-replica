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

select {{ dbt_utils.star(ref('fincrime_monitoring_risk_scoring_signals')) }}
from {{ ref('fincrime_monitoring_risk_scoring_signals') }}
