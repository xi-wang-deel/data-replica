-- stg_deel_mobility__applications.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = '',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as visa_application_id,
        visa_type_id,
        agent_id,
        jira_issue_id,
        visa_immigration_assessment_id,

        -- Strings
        status,
        jira_issue_url,

        -- Numerics

        -- Booleans

        is_active,
        _fivetran_deleted,
        -- Dates

        expected_completion_date,
        -- Timestamps

        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility', 'applications') }}
    where
        _fivetran_deleted = false
)

select *
from final
