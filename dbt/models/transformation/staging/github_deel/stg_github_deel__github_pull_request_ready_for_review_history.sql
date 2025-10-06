-- stg_github_deel__github_pull_request_ready_for_review_history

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
        actor_id,
        {{ dbt_utils.generate_surrogate_key(['pull_request_id', 'actor_id', 'created_at']) }} as unique_key,

        -- Booleans
        ready_for_review as is_ready_for_review,

        -- Timestamps
        created_at,
        _fivetran_synced

    from {{ source('github', 'pull_request_ready_for_review_history') }}
)

select * from final
