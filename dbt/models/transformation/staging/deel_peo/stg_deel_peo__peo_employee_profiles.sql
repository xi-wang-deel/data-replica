--stg_deel_peo__peo_employee_profiles.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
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

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        accepted_electronic_consent_fill_date as accepted_electronic_consent_fill_at,
        acknowledged_wse_notice_date as acknowledged_wse_notice_at

        -- Semi-structured data


    from {{ source('deel_peo', 'peo_employee_profiles') }}
    where _fivetran_deleted = false
)

select *
from final
