-- stg_deel_public__ba_benefit_dependents.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
    -- IDs
        id as ba_benefit_dependent_id,
        employee_id,
        -- Strings
        beneficiary_type,
        dependent_type,
        lower(gender) as gender,
        relation_type,
        first_name,
        last_name,
        social_security_number,
        home_phone,
        work_phone,
        email,
        address,
        address_line_2,
        zip,
        city,
        state,
        country,
        -- Numerics
        benefit_precedence,
        benefit_percent,
        -- Booleans
        is_full_time_student,
        is_tobacco_user,
        has_disability,
        -- Dates
        date_of_birth,
        -- Timestamps
        created_at,
        updated_at
    -- Semi-structured data
    from
        {{ source('deel_public', 'ba_benefit_dependents') }}
    where _fivetran_deleted = false
)

select *
from final
