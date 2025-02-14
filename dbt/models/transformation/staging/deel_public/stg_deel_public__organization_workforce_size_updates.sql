-- stg_deel_public__organization_workforce_size_updates

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as organization_workforce_size_update_id,

        -- IDs
        profile_id,
        admin_user_id,
        organization_id,

        -- Strings

        -- Numerics
        size,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'organization_workforce_size_updates') }}
    where _fivetran_deleted = false
)

select *
from final
