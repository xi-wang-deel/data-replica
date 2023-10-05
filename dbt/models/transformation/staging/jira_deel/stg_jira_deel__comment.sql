-- stg_jira_deel__comment.sql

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
        issue_id,
        author_id,
        update_author_id,
        body,
        created,
        updated,
        is_public,
        _fivetran_synced
    from
        {{ source('jira', 'comment') }}
)

select *
from final
