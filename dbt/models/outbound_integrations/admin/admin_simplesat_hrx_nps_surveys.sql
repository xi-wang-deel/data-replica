{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'simplesat',
    tags = ['simplesat'],
    enabled = false
) }}

with final as (
    select *
    from {{ ref('simplesat_hrx_nps_surveys') }}
)

select *
from final
