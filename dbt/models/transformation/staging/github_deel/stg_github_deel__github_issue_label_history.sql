-- stg_github_deel__github_issue_label_history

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
        label_id,
        actor_id,
        {{ dbt_utils.generate_surrogate_key(['issue_id', 'label_id', 'actor_id', 'updated_at']) }} as unique_key,

        -- Booleans
        labeled as is_labeled,

        -- Timestamps
        updated_at,
        _fivetran_synced

    from {{ source('github', 'issue_label_history') }}
)

select * from final
