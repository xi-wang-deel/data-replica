-- fact_cdd_core.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'product']
) }}

with final as (
    select *
    from {{ ref('int_cdd_core') }}
)

select *
from final
