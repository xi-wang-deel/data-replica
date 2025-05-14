-- stg_deel_managed_hr__middesk_registrations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_managed_hr',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as middesk_registration_id,
        middesk_registration_id as middesk_registration_oid,
        legal_entity_id,
        organization_id,
        deel_profile_id,

        -- Strings
        state as middesk_registration_state,
        status as middesk_registration_status,
        registration_url,
        city,

        --Booleans
        wants_foreign_reg,
        wants_sui,
        wants_swh,
        wants_local_reg,
        is_peo,

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        items,
        agencies

    from {{ source('deel_managed_hr', 'middesk_registrations') }}
    where _fivetran_deleted = false
)

select *
from final
