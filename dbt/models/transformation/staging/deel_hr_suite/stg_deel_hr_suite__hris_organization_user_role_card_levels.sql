-- stg_deel_hr_suite__hris_organization_user_role_card_levels

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as hris_user_role_card_level_id,

        -- IDs
        assigned_by_hris_organization_user_id,
        hris_organization_user_id,
        role_card_level_id,
        role_card_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,
        updated_at,
        deleted_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'hris_organization_user_role_card_levels') }}
    where _fivetran_deleted = false
)

select *
from final
