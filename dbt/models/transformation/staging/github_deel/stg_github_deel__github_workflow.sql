-- stg_github_deel__github_workflow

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
        id as workflow_id,
        repository_id,

        -- String
        name,
        path,
        state,

        -- Boolean
        _fivetran_deleted as is_fivetran_deleted,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('github', 'workflow') }}
)

select * from final
