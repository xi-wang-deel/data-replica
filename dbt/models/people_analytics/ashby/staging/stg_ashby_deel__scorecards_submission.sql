-- stg_ashby_deel__scorecards_submission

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
        -- Primary Key

        -- IDs
        application_id,
        scorecard_submission_id,
        imported_id,
        submitted_by_user_id,
        organization_id,
        application_history_id,
        source_id,
        source_form_definition_id,

        -- Strings
        source,
        imported_overall_rating,

        -- Numerics
        overall_recommendation,

        -- Booleans

        -- Dates

        -- Timestamps
        scorecard_submission_updated_at,
        scorecard_submission_created_at,
        submitted_at,

        -- Semi-structured data
        form_submission

        -- Other

    from {{ source('shares', 'scorecard_submission') }}
)

select *
from final
