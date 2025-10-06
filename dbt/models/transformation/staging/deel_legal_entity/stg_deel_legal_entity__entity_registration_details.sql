-- stg_deel_legal_entity__entity_registration_details.sql

{{ config(
    materialized = 'view',
    schema = 'deel_legal_entity',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as entity_registration_details_id,
        registration_output_field_id,
        entity_registration_id,
        public_id,

        -- Strings
        value,

        -- Numerics

        -- Booleans
        is_active,

        -- Dates
        effective_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_legal_entity_stream', 'entity_registration_details') }}
    where
        "_meta/op" != 'd'
)

select *
from final
