--stg_deel_peo__peo_contracts.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id,
        deel_contract_id,
        deel_address_id,
        deel_contract_oid,
        nullif(prism_client_id, '') as prism_client_id,
        nullif(prism_employee_id, '') as prism_employee_id,

        -- Strings
        i9_alien_registration_number,
        i94_admission_number,
        i9_foreign_passport_number,
        i9_passport_issuing_country,
        citizen_status,
        fed_file_status,
        state_code,
        employee_status_code,
        employee_type_code,
        benefits_group,
        pay_rate,
        pay_period,
        pay_method,
        work_state_file_status,
        home_state_file_status,
        peo_contract_status,
        job_code,
        gender,
        marital_status,
        work_location_code,
        zip_code,
        ssn,
        first_name,
        last_name,
        address,
        city,
        pay_group,
        -- Numerics

        -- Booleans
        is_rehire,
        
        -- Dates
        birth_date,
        peo_start_date::date as peo_start_date,
        orig_hire_date::date as orig_hire_date,
        last_hire_date::date as last_hire_date,
        i9_alien_registration_expiration::date as i9_alien_registration_expiration_date,
        is_active,
        prism_active_date::timestamp_tz as prism_active_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        active_date::timestamp_tz as activated_at,
        deactivated_date::timestamp_tz as deactivated_at

        -- Semi-structured data


    from {{ source('deel_peo_stream', 'peo_contracts') }}
    where "_meta/op" != 'd'
)

select *
from final
