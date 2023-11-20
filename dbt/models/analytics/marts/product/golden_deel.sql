-- golden_deel.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    unique_key = 'organization_id',
    tags = ['hourly', 'product'],
) }}


with final as (
    select *
    from {{ ref('int_golden_deel') }}
)

select * from final
