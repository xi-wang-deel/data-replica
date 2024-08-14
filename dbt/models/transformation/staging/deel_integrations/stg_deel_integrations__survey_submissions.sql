-- stg_deel_integrations__survey_submissions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        -- IDs
        id as survey_submission_id,
        organization_id,
        submitted_by as user_id,

        -- Strings
        variant,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,

        -- Semi-structured data
        apps as apps_survey_data
    from {{ source('deel_integrations', 'survey_submissions') }}
    where _fivetran_deleted = false
)

select *
from final
