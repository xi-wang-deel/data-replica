-- deel_community_visit_events.sql

{{
  config(
    materialized = 'table',
    unique_key = 'document_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_community',
    tags = ['daily'],
    enabled = false
  )
}}

with final as (
    select *
    from {{ ref('stg_deel_community__community_bulk_data') }}
)

select *
from final
