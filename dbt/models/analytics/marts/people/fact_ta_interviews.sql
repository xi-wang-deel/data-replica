-- fact_ta_interviews.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
  )
}}


with final as (
    select
        -- Strings
        interviews_interviewer as interviewer,
        interviews_interviewers_job_title as interviewers_job_title,
        interviews_interview_title as interview_title,

        -- Numerics
        sum(number_of_interviews::number) as number_of_interviews,
        sum(case
            when hours_interview_time = '-' then null
            else
                round(
                    coalesce(regexp_substr(hours_interview_time, '(\\d+) hours?', 1, 1, 'i', 1), 0)::float
                    + coalesce(regexp_substr(hours_interview_time, '(\\d+) minutes?', 1, 1, 'i', 1), 0)::float / 60, 2
                )
        end) as hours_interview_time,
        sum(case
            when hours_sum_all_interviewer_time = '-' then null
            else
                round(
                    coalesce(regexp_substr(hours_sum_all_interviewer_time, '(\\d+) hours?', 1, 1, 'i', 1), 0)::float
                    + coalesce(regexp_substr(hours_sum_all_interviewer_time, '(\\d+) minutes?', 1, 1, 'i', 1), 0)::float / 60, 2
                )
        end) as hours_sum_all_interviewer_time,

        -- Timestamps
        inserted_at

    from
        {{ source('google_sheets_inhouse_ingestion', 'ashby_interviews') }}
    group by 
        interviews_interviewer,
        interviews_interviewers_job_title,
        interviews_interview_title,
        inserted_at
)

select *
from final
