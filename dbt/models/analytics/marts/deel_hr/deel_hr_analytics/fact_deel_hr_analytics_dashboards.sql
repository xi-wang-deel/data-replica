-- fact_deel_hr_analytics_dashboards

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['daily']
  )
}}

with final as (

    select {{ dbt_utils.star(from=ref('int_deel_hr_analytics_dashboards'),
      except=['meta_op', 'flow_published_at', '_record_merged_at', 'flow_document']) }}
    from {{ ref('int_deel_hr_analytics_dashboards') }}
)

select * from final
