--  ic_health_insurance.sql

{{
  config(
    materialized = 'table',
    unique_key = 'health_insurance_enrollment_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['daily'],
  )
}}

with final as (
    select
        -- IDs
        hei.health_insurance_enrollment_id,
        hei.public_id,
        hei.contract_id,
        hei.plan_id,
        hei.hris_profile_id,
        hei.group_id,
        hei.external_member_id,

        -- Strings
        hei.status,
        hei.enrollment_type,
        hei.plan_type,

        -- Numerics
        hei.price_when_subscribed,
        count(heid.health_insurance_enrollment_dependents_id) as number_of_dependents,
        sum(sr.amount) as total_invoice_amount_in_usd,

        -- Booelans
        hei.is_worldwide,

        -- Dates
        hei.next_invoicing_date,
        hei.start_date,

        -- Timestamps
        hei.created_at,
        hei.updated_at
    from {{ ref('stg_deel_public__health_insurance_enrollments') }} as hei
        left join {{ ref('stg_deel_public__health_insurance_enrollment_dependents') }} as heid
            on hei.health_insurance_enrollment_id = heid.health_insurance_enrollment_id
        left join {{ ref('stg_deel_public__service_reports') }} as sr
            on hei.health_insurance_enrollment_id = sr.health_insurance_id
    group by all
)

select *
from final
