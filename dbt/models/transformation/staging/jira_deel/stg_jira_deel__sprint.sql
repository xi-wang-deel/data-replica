-- stg_jira_deel__sprint

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        -- IDs
        id as sprint_id,
        board_id,

        -- Strings
        name,
        goal,
        state,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        start_date,
        end_date,
        complete_date,
        _fivetran_synced,
        _fivetran_deleted

        -- Semi-structured data


    from
        {{ source('jira', 'sprint') }}
)

select *
from final
