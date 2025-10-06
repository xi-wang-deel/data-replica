-- stg_github_deel__github_issue_mention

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
        issue_id,
        user_id,
        {{ dbt_utils.generate_surrogate_key(['issue_id', 'user_id', 'updated_at']) }} as unique_key,

        -- Timestamps
        updated_at,
        _fivetran_synced

    from {{ source('github', 'issue_mention') }}
)

select * from final
