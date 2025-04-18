-- rpt_client_payment_prefunding_limit_forecast_full.sql
{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_unload',
    tags = ['s3_unload_payroll_forecast']
) }}


select object_construct(*)
from {{ ref('rpt_client_payment_prefunding_limit_forecast') }}
