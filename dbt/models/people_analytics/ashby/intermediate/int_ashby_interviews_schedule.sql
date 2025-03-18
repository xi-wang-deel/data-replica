-- int_ashby_interviews_schedule.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'int_recruiting',
    tags = ['people','ashby']
  )
}}

with expanded_array as (
    select
        i.interview_schedule_id,
        lf.value['endTimeISO'] as end_time,
        lf.value['startTimeISO'] as start_time,
        datediff(minute, start_time, end_time) as minutes_taken
    from {{ ref('stg_ashby_deel__interviews_schedule') }} as i,
        lateral flatten(input => i.external_invites) as lf
),

final as (
    select
        i.*,
        i.current_auto_schedule_request['jobId'] as job_id,
        i.current_auto_schedule_request['candidateId'] as candidate_id,
        e.minutes_taken
    from {{ ref('stg_ashby_deel__interviews_schedule') }} as i
        left join expanded_array as e
            on i.interview_schedule_id = e.interview_schedule_id
)


select * from final
