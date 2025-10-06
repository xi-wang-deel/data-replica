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

        -- IDs
        user_id,
        {{ dbt_utils.generate_surrogate_key(['user_id', 'email']) }} as unique_key,

        -- Strings
        email,
        name,

        -- Booleans

        -- Numerics

        -- Dates

        -- Timestamps
        _fivetran_synced

    from {{ source('github','user_email') }}
)

select * from final
