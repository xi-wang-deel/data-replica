-- golden_deel.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'organization_id',
    tags = ['hourly', 'product', 'golden_deel'],
) }}


with final as (
    select *
    from {{ ref('int_golden_deel') }}
)

select * from final
