-- dim_jobs_to_be_done_attributes

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['core', 'jobs_to_be_done'],
  )
}}

with final as (
    select
        att.unique_key,
        att.job_name,
        att.start_event,
        att.end_event,
        att.time_limit_minutes,
        att.vertical,
        att.team,
        att.start_event_property_name,
        att.start_event_property_values,
        att.end_event_property_name,
        att.end_event_property_values
    from {{ ref('int_jobs_to_be_done_attributes') }} as att
)

select *
from final
