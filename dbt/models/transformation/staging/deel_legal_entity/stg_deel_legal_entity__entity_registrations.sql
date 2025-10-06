-- stg_deel_legal_entity__entity_registrations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_legal_entity',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as entity_registration_id,
        oid as entity_registration_oid,
        legal_entity_id,
        agency_id,
        levying_agency_id,

        -- Strings
        status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_legal_entity_stream', 'entity_registrations') }}
    where
        "_meta/op" != 'd'
)

select *
from final
