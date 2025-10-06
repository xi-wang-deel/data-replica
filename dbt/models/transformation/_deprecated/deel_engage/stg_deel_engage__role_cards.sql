-- stg_deel_engage__role_cards

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'role_card_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as role_card_id,
        role_card_group_id,
        company_id,
        visibility_id,
        duplicated_from_id,
        career_leveling_framework_id,

        -- Strings
        title,

        -- Numerics
        position,

        -- Booleans
        is_template,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'role_cards') }}
    where
        _fivetran_deleted = false
)

select * from final
