-- stg_jira_deel__service.sql

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        id as service_desk_id,
        name,
        _fivetran_synced
    from
        {{ source('jira', 'service') }}
)

select *
from final
