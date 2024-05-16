-- product_recs_v1_full.sql

{{
    config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_unload',
    tags = ['s3_unload_daily']
    )
}}


select *
from {{ source('dbt_machine_learning', 'product_recs_v1') }}
