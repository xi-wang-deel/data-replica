-- fact_eor_health_providers.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor'],
    enabled = False
) }}

with final as (
    select
        eor_id,
        health_provider_id
    from
        {{ ref('stg_deel_public__eor_health_providers') }}
)

select *
from final
