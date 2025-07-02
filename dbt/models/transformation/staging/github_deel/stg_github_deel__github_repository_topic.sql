-- stg_github_deel__github_repository_topic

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
        repository_id,
        {{ dbt_utils.generate_surrogate_key(['repository_id', 'name']) }} as unique_key,

        -- Strings
        name,

        -- Timestamps
        _fivetran_synced

    from {{ source('github', 'repository_topic') }}
)

select * from final
