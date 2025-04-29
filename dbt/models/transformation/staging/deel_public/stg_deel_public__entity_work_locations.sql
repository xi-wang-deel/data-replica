-- stg_deel_public__entity_work_locations.sql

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
        id as entity_work_location_id,
        legal_entity_id,
        physical_address_id,
        mailing_address_id,
        state_registration_id,
        local_registration_id,
        public_id,

        -- Strings
        local_jurisdiction,
        state_jurisdiction,
        country,
        name,

        -- Numerics
        -- Booleans
        is_wfh,

        -- Dates
        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'entity_work_locations') }}
    where _fivetran_deleted = false
)

select *
from final
