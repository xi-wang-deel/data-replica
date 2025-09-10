-- jobs_to_be_done.sql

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
        unique_key,
        user_uuid,
        job_name,
        reporting_date,
        start_time,
        end_time,
        time_seconds_to_completion,
        time_minutes_to_completion,
        is_completed
    from {{ ref('int_jobs_to_be_done') }}
)

select *
from final