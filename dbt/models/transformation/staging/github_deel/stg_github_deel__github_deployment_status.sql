-- stg_github_deel__github_deployment_status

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
        id as deployment_status_id,
        deployment_id,
        creator_id,

        -- String
        environment,
        state,
        description,

        -- Boolean
        _fivetran_deleted as is_deleted,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('github', 'deployment_status') }}
)

select * from final
