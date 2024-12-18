-- stg_deel_public__health_insurance_enrollments.sql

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
        id as health_insurance_enrollment_id,
        public_id,
        contract_id,
        plan_id,
        hris_profile_id,
        group_id,
        external_member_id,

        -- Strings
        status,
        enrollment_type,
        plan_type,

        -- Numerics
        price_when_subscribed,

        -- Booelans
        is_worldwide,

        -- Dates
        next_invoicing_date,
        start_date,

        -- Timestamps
        cancelled_at,
        created_at,
        updated_at

    from {{ source('deel_public', 'health_insurance_enrollments') }}
    where
        _fivetran_deleted = false
        and id not in (578, 612) -- TODO: Devs said this is not the expected behaviour, remove this filter after the issue has a permanent fix
)

select *
from final
