-- stg_ashby_deel__interview_stages.sql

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
        -- IDs
        interview_stage_id,
        organization_id,
        interview_plan_id,
        imported_id,
        interview_stage_group_id,
        built_in_id,

        -- Strings
        interview_stage_title,
        stage_type,

        -- Booleans
        is_default_stage,
        archived as is_archived,

        -- Timestamps
        interview_stage_created_at,
        interview_stage_updated_at

    from
        {{ source('shares', 'interview_stage') }}
)

select *
from final
