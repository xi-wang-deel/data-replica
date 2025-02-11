-- stg_github_deel__github_user_email

{{
  config(
    materialized = 'view',
    schema = 'github',
    tags = ['github']
  )
}}

with final as (
    select
        email,
        user_id,
        name,
        _fivetran_synced
    from {{ source('github','user_email') }}
)

select * from final
