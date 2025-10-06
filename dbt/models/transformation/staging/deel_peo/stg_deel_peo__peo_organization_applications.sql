--stg_deel_peo__peo_organization_applications.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_organization_application_id,
        organization_id,
        legal_entity_public_id,

        -- Strings
        status,

        -- Numerics

        -- Booleans
        epli_insurance as has_epli_insurance,
        create_new_entity as is_new_entity_creation_required,
        array_contains('BENEFITS_ADMIN'::variant, services) as is_medical_dental_vision_enabled,
        array_contains('WORKERS_COMPENSATION'::variant, services) as is_compensation_insurance_enabled,
        array_contains('401K_OFFERINGS'::variant, services) as is_401_retirement_enabled,

        -- Dates
        peo_start_date::timestamp_tz as peo_start_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(services::varchar) as services

    from {{ source('deel_peo_stream', 'peo_organization_applications') }}
    where "_meta/op" != 'd'
)

select *
from final
