-- stg_jira_deel__version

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
        projectid as project_id,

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
        startdate::timestamp_tz as start_date,
        releasedate::timestamp_tz as release_date

        -- Semi-structured data

    from
        {{ source('jira_stream','project_versions') }}
    where "_meta/op" != 'd'
)

select *
from final
