-- stg_deel_engage__role_card_competencies

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'role_card_competency_id',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        -- IDs
        id as role_card_competency_id,
        role_card_id,
        competency_id,

        -- Numerics
        position,

        -- Booleans
        _fivetran_deleted,

        -- Dates
        created_at,
        updated_at,

        -- Timestamps
        _fivetran_synced

    from {{ source('zavvy_public', 'role_card_competencies') }}
    where
        _fivetran_deleted = false
)

select *
from final