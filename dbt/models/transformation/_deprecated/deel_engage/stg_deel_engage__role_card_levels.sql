-- stg_deel_engage__role_card_levels

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'role_card_level_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as role_card_level_id,
        role_card_id,
        career_leveling_framework_level_id,

        -- Strings
        title as role_card_level_title,
        label as role_card_level_label,

        -- Numerics
        position as role_card_level_position,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'role_card_levels') }}
    where
        _fivetran_deleted = false
)

select * from final
