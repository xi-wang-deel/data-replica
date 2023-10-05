-- stg_jira_deel__status_category.sql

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
