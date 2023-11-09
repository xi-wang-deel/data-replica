-- client_scoring_monthly.sql

{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_unload',
    tags = ['s3_unload_monthly']
) }}

select
    organization_id,
    prediction,
    probability
from {{ ref('client_scoring') }}
where
    month >= '{{ var("start_date") }}'
    and month < '{{ var("end_date") }}'
