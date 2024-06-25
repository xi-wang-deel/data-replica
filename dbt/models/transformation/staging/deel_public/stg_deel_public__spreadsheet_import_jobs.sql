-- stg_deel_public__spreadsheet_import_jobs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id,
        oid,
        creator_profile_id,
        organization_id,

        -- Strings
        status,
        status_reason,
        type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        metadata

    from {{ source('deel_public', 'spreadsheet_import_jobs') }}
    where _fivetran_deleted = false
)

select *
from final
