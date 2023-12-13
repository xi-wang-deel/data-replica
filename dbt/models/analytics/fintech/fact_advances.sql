-- fact_advances.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'fintech',
    tags = ['hourly', 'fintech']
) }}


with final as (
    select *
    from {{ ref('int_deel_advances') }}
)

select *
from final
