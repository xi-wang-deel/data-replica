-- stg_deel_compliance__aml_screenings

{{
  config(
    materialized = 'view',
    schema = 'deel_compliance',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as aml_screening_id,

        -- IDs
        entity_id,
        provider,
        organization_id,

        -- Strings
        pep_screening_status,
        client_reference,
        entity_type,
        adverse_media_screening_status,
        sanctions_screening_status,
        trigger_source,

        -- Numerics

        -- Booleans
        is_referred,
        request_succeed,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        created_at,
        updated_at,

        -- Semi-structured data
        request_payload,
        response_payload

        -- Other

    from {{ source('deel_compliance', 'aml_screenings') }}
    where
        _fivetran_deleted = false
        and
        deleted_at is null
)

select *
from final
