-- stg_jira_deel__field_option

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
        optionid as parent_id, 
        value as field_option_name,
        "_meta/op" = 'd' as _record_deleted,
        flow_published_at::timestamp_tz as _fivetran_synced,
    from
        {{ source('jira_stream', 'issue_custom_field_options') }}
)

select *
from final
