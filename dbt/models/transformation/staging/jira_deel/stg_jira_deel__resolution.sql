-- stg_jira_deel__resolution.sql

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
        {{ source('jira', 'resolution') }}
)

select *
from final
