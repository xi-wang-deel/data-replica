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
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(request_payload::varchar) as request_payload,
        parse_json(response_payload::varchar) as response_payload

        -- Other

    from {{ source('deel_compliance_stream', 'aml_screenings') }}
    where
        "_meta/op" != 'd'
        and
        deleted_at is null
)

select *
from final
