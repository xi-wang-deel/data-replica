-- safeguardpay_deelers_information.sql

{{ 
    config(
        materialized = 'view',
        transient = true,
        database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
        schema = 's3_unload',
        tags = ['s3_unload_daily']
    ) 
}}

select object_construct(*) as data
from {{ ref('dim_deelers_information') }}
