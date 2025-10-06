-- stg_github_deel__github_deployment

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
        id as deployment_id,
        commit_sha,
        creator_id,

        -- Environment
        environment,
        original_environment,
        ref,
        task,
        description,
        payload,

        -- Booleans
        production_environment as is_production_environment,
        transient_environment as is_transient_environment,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('github', 'deployment') }}
)

select * from final
