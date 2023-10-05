-- stg_jira_deel__sprint.sql

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        id as sprint_id,
        name,
        start_date,
        end_date,
        complete_date,
        board_id,
        _fivetran_synced,
        goal,
        _fivetran_deleted,
        state
    from
        {{ source('jira', 'sprint') }}
)

select *
from final
