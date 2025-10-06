-- stg_jira_deel__project_category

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
        id,

        -- Strings
        name,
        description,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        flow_published_at::timestamp_tz as _fivetran_synced,
        flow_published_at::timestamp_tz as _record_synced_at

        -- Semi-structured data



    from
        {{ source('jira_stream', 'project_categories') }}
)

select *
from final
