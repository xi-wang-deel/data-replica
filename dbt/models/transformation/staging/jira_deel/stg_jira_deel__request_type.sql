-- stg_jira_deel__request_type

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
        id as request_id,
        servicedeskid as service_desk_id,
        issuetypeid as issue_type_id,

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
        {{ source('jira_stream', 'request_types') }}
    where
        id is not null
)

select *
from final
