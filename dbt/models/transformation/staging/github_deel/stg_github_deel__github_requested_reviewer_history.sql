-- stg_github_deel__github_requested_reviewer_history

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
        requested_id,
        {{ dbt_utils.generate_surrogate_key(['pull_request_id', 'actor_id', 'requested_id', 'created_at']) }} as unique_key,

        -- Strings
        requested_reviewer_type,

        -- Booleans
        removed as is_removed,

        -- Timestamps
        created_at,
        _fivetran_synced

    from {{ source('github', 'requested_reviewer_history') }}
)

select * from final
