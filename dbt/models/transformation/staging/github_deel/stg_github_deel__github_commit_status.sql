-- stg_github_deel__github_commit_status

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
        id as status_id,

        -- Foreign Keys
        commit_sha,

        -- Strings
        context,
        state,
        description,
        target_url,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('github', 'commit_status') }}
)

select * from final
