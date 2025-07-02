-- stg_github_deel__github_label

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
        id as label_id,

        -- Strings
        name,
        url,
        color,
        description,

        -- Numerics

        -- Booleans
        is_default,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

    from {{ source('github','label') }}
)

select * from final
