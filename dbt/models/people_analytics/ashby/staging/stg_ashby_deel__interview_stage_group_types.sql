-- stg_ashby_deel__interview_stage_group_types.sql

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
        interview_stage_group_type_id,
        organization_id,

        -- Strings
        stage_type,
        interview_stage_group_type_title,

        -- Numerics
        interview_stage_group_type__order,

        -- Booleans
        is_relevant_for_funnel,
        is_default_stage,

        -- Timestamps
        interview_stage_group_type_created_at,
        interview_stage_group_type_updated_at

    from
        {{ source('shares', 'interview_stage_group_type') }}
)

select *
from final
