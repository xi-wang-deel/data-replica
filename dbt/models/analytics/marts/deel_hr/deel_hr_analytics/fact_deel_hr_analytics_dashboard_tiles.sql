-- fact_deel_hr_analytics_dashboard_tiles

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['daily']
  )
}}

with final as (
    select {{ dbt_utils.star(from=ref('stg_deel_reports_stream__dashboard_tiles'), 
      except=['meta_op', 'flow_published_at', '_record_merged_at', 'flow_document', 'layout', 'meta']) }}
    from {{ ref('stg_deel_reports_stream__dashboard_tiles') }}
)

select * from final
