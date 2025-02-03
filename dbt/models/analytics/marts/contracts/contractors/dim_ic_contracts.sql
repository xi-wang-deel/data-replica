-- dim_ic_contracts.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['hourly']
) }}

with final as (
    select *
    from {{ ref('int_ic_contracts') }}
)

select *
from final
