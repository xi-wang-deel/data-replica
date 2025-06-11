-- stg_deel_public__health_insurance_enrollment_dependents.sql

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
        id as health_insurance_enrollment_dependents_id,
        health_insurance_enrollment_id,
        organization_id,
        external_member_id,

        -- Strings
        first_name,
        last_name,
        email,
        gender,
        relationship,

        -- Numerics
        price_when_subscribed,

        -- Dates
        next_invoicing_date,
        birthdate,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'health_insurance_enrollment_dependents') }}
    where
        _fivetran_deleted = false
)

select *
from final
