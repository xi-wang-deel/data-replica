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
        id as request_id,
        servicedeskid as service_desk_id,
        name,
        description,
        issuetypeid as issue_type_id,
        flow_published_at::timestamp_tz as _fivetran_synced,
        flow_published_at::timestamp_tz as _record_synced_at
    from
        {{ source('jira_stream', 'request_types') }}
    where
        id is not null
)

select *
from final
