-- stg_deel_public__organization_workforce_sizes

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
        id as organization_workforce_sizes_id,
        -- IDs
        organization_id,

        -- Strings

        -- Numerics
        workforce_size_filing_skips,
        size,

        -- Booleans
        is_workforce_size_filing_required,

        -- Dates

        -- Timestamps
        updated_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'organization_workforce_sizes') }}
    where _fivetran_deleted = false
)

select *
from final
