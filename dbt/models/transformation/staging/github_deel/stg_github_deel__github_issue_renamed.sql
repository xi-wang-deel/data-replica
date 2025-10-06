-- stg_github_deel__github_issue_renamed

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
        actor_id,
        {{ dbt_utils.generate_surrogate_key(['issue_id', 'actor_id', 'updated_at', 'from_name', 'to_name']) }} as unique_key,

        -- Strings
        from_name,
        to_name,

        -- Timestamps
        updated_at,
        _fivetran_synced

    from {{ source('github', 'issue_renamed') }}
)

select * from final
