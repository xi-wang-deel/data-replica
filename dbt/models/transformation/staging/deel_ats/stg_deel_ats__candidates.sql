-- stg_deel_ats__candidates

{{
  config(
    materialized = 'view',
    schema = 'deel_ats',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as candidates_id,
        -- IDs
        organization_id,
        imported_id,
        import_session_id,
        numeric_id,

        -- Strings
        last_name,
        first_name,
        source,
        pic_url,
        email,
        phone_number,
        linkedin_profile_url,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'candidates') }}
    where _fivetran_deleted = false
)

select *
from final
