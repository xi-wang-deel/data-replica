--dim_revenue_stream.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue',
    tags = ['hourly']
) }}

with final as (
    select * from {{ ref('stg_deel_revenue__revenue_streams') }}
)

select * from final
