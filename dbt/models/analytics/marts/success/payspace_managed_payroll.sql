-- payspace_managed_payroll.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with payspace_managed_payroll as (
    select *
    from {{ ref('int_payspace_managed_payroll') }}
),

final as (
    select
        -- IDs
        unique_key,

        -- Strings
        country,
        account_manager_name,
        case_title,
        implementation_type,
        local_currency,
        payspace_edition,
        opportunity_name,
        opportunity_owner_name,
        implementation_stage,
        account_name,
        business_manager_name,

        -- Numbers
        mrr_in_local_currency,
        mrr_in_usd,
        days_implementation_duration,

        -- Dates
        case_created_date,
        expected_go_live_date
    from payspace_managed_payroll
)

select *
from final
