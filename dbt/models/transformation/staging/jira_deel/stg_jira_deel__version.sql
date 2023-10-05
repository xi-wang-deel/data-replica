-- stg_jira_deel__version.sql

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select

        -- IDs
        id as version_id,
        project_id as project_id,

        -- Strings
        name as version_name,
        description as version_description,

        -- Numerics

        -- Booleans
        archived as is_archived,
        released as is_released,
        overdue as is_overdue,

        -- Dates

        -- Timestamps
        start_date,
        release_date

        -- Semi-structured data

    from
        {{ source('jira','version') }}
)

select *
from final


