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
        -- IDs
        id as board_id,

        -- Strings
        name as board_name,
        type as board_type,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        flow_published_at::timestamp_tz as _fivetran_synced,
        flow_published_at::timestamp_tz as _record_synced_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        "_meta/op" = 'd' as _record_deleted

        -- Semi-structured data



    from
        {{ source('jira_stream', 'boards') }}
    where
        "_meta/op" != 'd'
        and id is not null
)

select *
from final
