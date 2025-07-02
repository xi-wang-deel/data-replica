-- stg_github_deel__github_workflow_run_pull_request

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
        pull_request_id,
        workflow_run_id,
        {{ dbt_utils.generate_surrogate_key(['workflow_run_id', 'pull_request_id']) }} as unique_key,

        -- Timestamps
        _fivetran_synced

    from {{ source('github', 'workflow_run_pull_request') }}
)

select * from final
