-- stg_jira_deel__user.sql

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
        locale,
        time_zone,
        email,
        name as user_name,
        username,
        _fivetran_synced
    from {{ source('jira', 'user') }}
)

select *
from final
