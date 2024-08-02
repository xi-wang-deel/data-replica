-- stg_jira_deel__project_category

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
        _fivetran_synced
    from
        {{ source('jira', 'project_category') }}
)

select *
from final
