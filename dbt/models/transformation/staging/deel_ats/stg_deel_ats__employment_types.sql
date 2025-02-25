-- stg_deel_ats__employment_types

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
        id as employment_type_id,

        -- IDs
        organization_id,

        -- Strings
        name,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'employment_types') }}
    where _fivetran_deleted = false
)

select *
from final
