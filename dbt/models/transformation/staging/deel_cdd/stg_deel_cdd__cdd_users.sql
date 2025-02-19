-- stg_deel_cdd__cdd_users

{{
  config(
    materialized = 'view',
    schema = 'deel_cdd',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as cdd_user_id,

        -- IDs
        middle_name,
        tax_id,
        cdd_core_id,
        address_id,
        organization_id,

        -- Strings
        citizenship,
        last_name,
        first_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        dob,
        created_at,
        _fivetran_synced,
        updated_at,

        -- Semi-structured data
        responsibilities

        -- Other

    from {{ source('deel_cdd', 'cdd_users') }}
    where
        _fivetran_deleted = false
        and
        deleted_at is null
)

select *
from final
