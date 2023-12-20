-- deel_mobility_application_stage_duration.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}


with final as (
    select
        app_stage_duration.unique_key,
        app_stage_duration.id,
        app_stage_duration.status,
        app_stage_duration.hours_to_process,
        app_stage_duration.is_last_stage
    from
        {{ ref('int_deel_mobility__application_stage_duration') }} as app_stage_duration
        inner join {{ ref('deel_mobility_visa_applications') }} as immigration_assessments
            on immigration_assessments.visa_application_id = app_stage_duration.id
)

select *
from final
