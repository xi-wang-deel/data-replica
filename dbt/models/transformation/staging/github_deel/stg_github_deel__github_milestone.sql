-- stg_github_deel__github_milestone

{{
  config(
    materialized = 'view',
    schema = 'github',
    tags = ['github']
  )
}}

with final as (
    select

        -- IDs
        id as milestone_id,
        repository_id,
        creator_id,

        -- Strings
        title,
        description,
        state,

        -- Boolean
        is_deleted,

        -- Numerics
        number as milestone_number,

        -- Timestamps
        created_at,
        updated_at,
        closed_at,
        due_on,
        _fivetran_synced

    from {{ source('github', 'milestone') }}
)

select * from final
