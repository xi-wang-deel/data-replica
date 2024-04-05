-- stg_github_deel__github_label.sql

{{
  config(
    materialized = 'view',
    schema = 'github',
    tags = ['github']
  )
}}

with final as (
    select
        id as label_id,
        name,
        url,
        color,
        description,
        is_default
    from {{ source('github','label') }}
)

select * from final
