-- stg_github_deel__github_workflow_run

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
        id as workflow_run_id,
        workflow_id,
        repository_id,
        actor_id,
        triggering_actor_id,
        head_sha,
        head_branch,

        -- Details
        name,
        event,
        status,
        conclusion,

        -- Numerics
        run_number,
        run_attempt,

        -- Timestamps
        created_at,
        updated_at,
        run_started_at,
        _fivetran_synced

    from {{ source('github', 'workflow_run') }}
)

select * from final
