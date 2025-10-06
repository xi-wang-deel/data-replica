-- stg_deel_engage__company_user_role_card_levels

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'user_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as company_user_role_card_level_id,
        role_card_id,
        role_card_level_id,
        company_user_id,
        assigned_by_company_user_id,

        -- Strings

        -- Numerics

        -- Booleans
        should_skip_assignment_notification,

        -- Dates

        -- Timestamps
        finished_at,
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('zavvy_public', 'company_user_role_card_levels') }}
    where
        _fivetran_deleted = false
)

select *
from final
