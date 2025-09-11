-- stg_jira_deel__comment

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
        issueid as issue_id,
        "author/accountId" as author_id,
        "updateAuthor/accountId" as update_author_id,
        "body/content" as body,
        to_timestamp_tz(
            regexp_replace(created, '\\+[0-9]{4}', '')
        ) as created,
        to_timestamp_tz(
            regexp_replace(updated, '\\+[0-9]{4}', '')
        ) as updated,
        jsdpublic as is_public,
        flow_published_at::timestamp_tz as _fivetran_synced,
        flow_published_at::timestamp_tz as _record_synced_at
    from
        {{ source('jira_stream', 'issue_comments') }}
)

select *
from final
