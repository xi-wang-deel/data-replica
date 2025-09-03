-- stg_deel_ops_workbench__ops_teams_live.sql

    {{
      config(
        materialized = 'view',
        schema = 'deel_ops_workbench',
        tags = ['workbench_live']
      )
    }}

with final as (
    select
        -- IDs
        id as ops_team_id,
        -- Strings
        name as team_name,
        -- Numerics
        ongoing_task_capacity,
        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
    -- Semi-structured data
    from
        {{ source('deel_ops_workbench_stream', 'ops_teams_live') }}
    where "_meta/op" != 'd'
)

select *
from final
