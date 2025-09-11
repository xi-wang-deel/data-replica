-- stg_jira_deel__board

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        id as board_id,
        name as board_name,
        type as board_type,
        flow_published_at::timestamp_tz as _fivetran_synced,
        flow_published_at::timestamp_tz as _record_synced_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        "_meta/op" = 'd' as _record_deleted
    from
        {{ source('jira_stream', 'boards') }}
    where
        "_meta/op" != 'd'
        and id is not null
)

select *
from final
