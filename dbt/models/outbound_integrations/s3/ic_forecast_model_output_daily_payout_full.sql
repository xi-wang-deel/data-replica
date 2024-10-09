-- ic_forecast_model_output_daily_payout_full.sql
{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_unload',
    tags = ['s3_unload_ic_forecast_model_output_daily_payout_full']
) }}


select object_construct(*)
from {{ ref('ic_forecast_model_output_daily_payout') }}
