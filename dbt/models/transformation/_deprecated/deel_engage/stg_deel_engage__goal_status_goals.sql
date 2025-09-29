-- stg_deel_engage__goal_status_goals

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'goal_status_goal_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- ids
        id as goal_status_goal_id,
        goal_id,
        goal_status_id,

        -- strings

        -- numerics

        -- dates

        -- timestamps
        created_at,
        updated_at,

        -- semi-structured data
        _fivetran_synced

    from {{ source('zavvy_public', 'goal_status_goals') }}
    where
        _fivetran_deleted = false
)

select *
from final
