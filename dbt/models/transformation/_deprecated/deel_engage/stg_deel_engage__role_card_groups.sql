-- stg_deel_engage__role_card_groups

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'role_card_group_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as role_card_group_id,
        company_id,

        -- Strings
        name as role_card_group_name,

        -- Numerics
        position as role_card_group_position,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'role_card_groups') }}
    where
        _fivetran_deleted = false
)

select * from final
