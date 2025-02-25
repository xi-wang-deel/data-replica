-- stg_deel_ats__job_employment_types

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
        id as job_employment_type_id,

        -- IDs
        organization_id,
        job_id,
        employment_type_id,

        -- Strings

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at,
        created_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'job_employment_types') }}
    where _fivetran_deleted = false
)

select *
from final
