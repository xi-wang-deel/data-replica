--stg_deel_peo__peo_employee_profiles.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id,
        deel_profile_id as deel_employee_profile_id,

        -- Strings
        emergency_contact_phone,
        emergency_contact_name,
        ethnicity,
        disability,
        veteran_status,
        union_status,
        emergency_contact_relationship,
        emergency_contact_email,

        -- Numerics

        -- Booleans
        accepted_electronic_consent_fill as has_accepted_electronic_consent_fill,
        is_waiting_for_ssn,
        is_payment_in_checks,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        accepted_electronic_consent_fill_date::timestamp_tz as accepted_electronic_consent_fill_at,
        acknowledged_wse_notice_date::timestamp_tz as acknowledged_wse_notice_at

        -- Semi-structured data


    from {{ source('deel_peo_stream', 'peo_employee_profiles') }}
    where "_meta/op" != 'd'
)

select *
from final
