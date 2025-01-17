-- fact_entity_implementation_boards.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['hourly']
) }}

with final as (
    select *
    from {{ ref('int_entity_implementation_boards') }}
)

select *
from final
