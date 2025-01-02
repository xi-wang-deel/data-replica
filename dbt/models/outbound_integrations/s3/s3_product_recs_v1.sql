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
from {{ ref('stg_data_science_deel__product_recs_v1') }}
