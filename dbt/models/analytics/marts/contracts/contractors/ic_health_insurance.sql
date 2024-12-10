--  ic_health_insurance.sql

{{
  config(
    materialized = 'view',
    unique_key = 'health_insurance_enrollment_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['daily'],
  )
}}

with final as (
    select
        -- IDs
        health_insurance_enrollment_id,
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

        -- Numerics
        price_when_subscribed,

        -- Dates
        next_invoicing_date,
        start_date,

        -- Timestamps
        created_at,
        updated_at
    from {{ ref('stg_deel_public__health_insurance_enrollments') }}
)

select *
from final
