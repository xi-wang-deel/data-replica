-- stg_deel_hr_suite__issued_certificates

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as issued_certificates_id,
        -- IDs
        assignment_id,
        organization_id,
        certifiable_id,
        revoked_by_hris_organization_user_id,
        received_by_hris_organization_user_id,
        certificate_id,
        issued_by_hris_organization_user_id,

        -- Strings
        certifiable_type_slug,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        issued_at::timestamp_tz as issued_at,
        created_at::timestamp_tz as created_at,
        revoked_at::timestamp_tz as revoked_at,
        expires_at::timestamp_tz as expires_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'issued_certificates') }}
    where "_meta/op" != 'd'
)

select *
from final
