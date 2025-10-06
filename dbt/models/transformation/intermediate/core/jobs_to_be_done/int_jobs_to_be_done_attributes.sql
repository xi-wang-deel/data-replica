-- int_jobs_to_be_done_attributes.sql
{{
  config(
    materialized = 'view',
    schema = 'core',
    tags = ['core', 'jobs_to_be_done']
  )
}}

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
from {{ ref('stg_data_team__jobs_to_be_done_attributes') }} as att
