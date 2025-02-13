-- fact_mobility_agents

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'agent_id',
    tags = ['daily', 'mobility']
  )
}}

with final as (
    select *
    from {{ ref('stg_deel_mobility__agents') }}
)

select *
from final
