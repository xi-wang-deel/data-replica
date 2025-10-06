-- stg_deel_managed_hr__middesk_communications.sql

{{ config(
    materialized = 'view',
    schema = 'deel_managed_hr',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as middesk_communication_id,
        middesk_communication_id as middesk_communication_oid,
        organization_id,
        middesk_registration_id as middesk_registration_oid,

        -- Strings
        state,
        agency,
        communication_type,
        document_url,
        subject,

        --Booleans

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_managed_hr_stream', 'middesk_communications') }}
    where "_meta/op" != 'd'
)

select *
from final
