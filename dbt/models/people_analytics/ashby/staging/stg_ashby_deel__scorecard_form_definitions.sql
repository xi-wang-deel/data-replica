-- stg_ashby_deel__scorecard_form_definitions

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people', 'ashby']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        organization_id,
        interview_id,
        local_to_id,
        imported_id,
        scorecard_form_definition_id,

        -- Strings
        import_source,
        local_to_type,
        scorecard_form_definition_title,

        -- Numerics

        -- Booleans
        is_default_form,
        is_archived,

        -- Dates

        -- Timestamps
        scorecard_form_definition_created_at,
        scorecard_form_definition_updated_at,

        -- Semi-structured data
        form_definition

        -- Other

    from {{ source('shares', 'scorecard_form_definition') }}
)

select *
from final
