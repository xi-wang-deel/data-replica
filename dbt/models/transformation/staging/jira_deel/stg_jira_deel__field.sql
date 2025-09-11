-- stg_jira_deel__field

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
        name as field_name,
        custom as is_custom,
        iff("schema/type" = 'array', true, false) as is_array,
        flow_published_at::timestamp_tz as _fivetran_synced,
        flow_published_at::timestamp_tz as _record_synced_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        "_meta/op" = 'd' as _record_deleted
    from
        {{ source('jira_stream', 'issue_fields') }}
    where
        id is not null
)

select *
from final
