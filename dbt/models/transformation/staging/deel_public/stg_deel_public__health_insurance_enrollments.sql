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
        try_to_numeric(price_when_subscribed::varchar, 38, 2) as price_when_subscribed,

        -- Booelans
        is_worldwide,

        -- Dates
        next_invoicing_date,
        start_date::timestamp_tz as start_date,

        -- Timestamps
        cancelled_at::timestamp_tz as cancelled_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'health_insurance_enrollments') }}
    where
        "_meta/op" != 'd'
)

select *
from final
