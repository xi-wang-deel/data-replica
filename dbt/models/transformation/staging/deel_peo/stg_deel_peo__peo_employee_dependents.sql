--stg_deel_peo__peo_employee_dependents.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_employee_dependent_id,
        peo_contract_id,
        benefit_id,
        organization_id,

        -- Strings
        first_name,
        last_name,
        gender,
        email,
        home_zip_code,
        home_address,
        home_city,
        home_state,
        ssn,
        beneficiary_type,
        benefit_relation_type,
        status,

        -- Numerics
        benefit_percent,

        -- Booleans
        is_tobacco_user,
        is_student,
        has_disability,
        is_beneficiary,

        -- Dates
        birth_date,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_peo', 'peo_employee_dependents') }}
    where _fivetran_deleted = false
)

select *
from final
