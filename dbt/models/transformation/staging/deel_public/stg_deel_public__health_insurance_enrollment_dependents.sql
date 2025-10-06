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
        try_to_numeric(price_when_subscribed::varchar, 38, 2) as price_when_subscribed,

        -- Dates
        next_invoicing_date,
        birthdate,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'health_insurance_enrollment_dependents') }}
    where
        "_meta/op" != 'd'
)

select *
from final
