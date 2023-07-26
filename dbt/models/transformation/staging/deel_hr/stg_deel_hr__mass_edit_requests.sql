-- stg_deel_public__mass_edit_requests.sql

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
        id as mass_edit_request_id,
        organization_id,
        created_by as requester_profile_id,

        -- Strings



        -- Numerics
        number_of_workers,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at

        -- Semi-structured data

    from {{ source('deel_public', 'mass_edit_request_snapshots') }}
    where _fivetran_deleted = false
)

select *
from final
