-- stg_deel_hr__mass_edit_requests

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
        created_at::timestamp_tz as created_at

        -- Semi-structured data

    from {{ source('deel_public_stream', 'mass_edit_request_snapshots') }}
    where "_meta/op" != 'd'
)

select *
from final
