-- stg_jira_deel__resolution

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        id,
        name,
        description,
        flow_published_at::timestamp_tz as _fivetran_synced,
        flow_published_at::timestamp_tz as _record_synced_at
    from
        {{ source('jira_stream', 'issue_resolutions') }}
)

select *
from final
