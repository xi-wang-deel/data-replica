-- stg_jira_deel__status_category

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
        _fivetran_synced
    from
        {{ source('jira', 'status_category') }}
)

select *
from final
