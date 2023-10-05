-- stg_jira_deel__user_group.sql

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        user_id,
        group_name,
        _fivetran_synced
    from
        {{ source('jira', 'user_group') }}
)

select *
from final
