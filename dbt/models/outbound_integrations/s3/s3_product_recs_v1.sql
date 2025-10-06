-- s3_product_recs_v1.sql

{{
    config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_unload',
    tags = ['s3_unload_daily']
    )
}}


select
    -- IDs
    organization_id,

    -- Strings
    product,

    -- Numbers
    recstrength,

    -- Booleans

    -- Timestamps
    saved_at

    -- Semi-structured
from {{ ref('stg_data_science_deel__product_recs_v1') }}
