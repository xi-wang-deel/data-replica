-- stg_jira_deel__board.sql

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        id as board_id,
        name as board_name,
        type as board_type,
        _fivetran_synced,
        _fivetran_deleted
    from
        {{ source('jira', 'board') }}
)

select *
from final
