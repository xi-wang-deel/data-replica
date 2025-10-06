-- stg_ashby_deel__applications_history

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people','ashby']
  )
}}

with final as (
    select
        -- ID
        application_history_id,
        organization_id,
        application_id,
        new_interview_stage_id,
        archive_reason_id,
        imported_id,
        previous_interview_stage_id,
        new_job_id,
        previous_job_id,

        -- Booleans
        is_transfer,

        -- Numerics
        sequence_number,

        -- Timestamps
        application_history_created_at,
        application_history_updated_at,
        entered_stage_at,
        left_stage_at

    from
        {{ source('shares', 'application_history') }}
)

select *
from final
