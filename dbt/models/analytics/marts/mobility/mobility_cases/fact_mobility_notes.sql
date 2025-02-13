-- fact_mobility_notes

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'note_id',
    tags = ['daily', 'mobility']
  )
}}

with final as (
    select *
    from {{ ref('stg_deel_mobility__notes') }}
)

select *
from final
