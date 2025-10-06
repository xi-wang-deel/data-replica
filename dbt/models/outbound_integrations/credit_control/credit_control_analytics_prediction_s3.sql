-- credit_control_analytics_prediction_s3.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'credit_control',
    tags = []
) }}
select *
from {{ ref('credit_control_analytics_prediction') }}
