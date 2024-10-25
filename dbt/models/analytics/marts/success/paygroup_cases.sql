-- paygroup_cases.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with paygroup_cases as (
    select *
    from {{ ref('int_paygroup_cases') }}
),

final as (
    select
        -- IDs
        case_number,

        -- Strings
        client_legal_name,
        client_group_name,
        country,
        implementation_manager_email,
        implementation_phase,
        actual_implementation_phase,
        paying_frequency,
        client_billing_currency,
        currency,
        mrr_currency,
        module,
        contract_billing_type,
        implementation_status,

        -- Numbers
        min_processing_fee_in_local_currency,
        estimated_mrr_in_local_currency,
        estimated_implementation_setup_fee_in_local_currency,
        estimated_hc_mrr_in_local_currency,
        charge_per_employee_per_month_in_local_currency,
        headcount_per_month,
        headcount_from_sales,

        estimated_mrr_in_usd,
        estimated_hc_mrr_in_usd,
        min_processing_fee_in_usd,
        estimated_implementation_setup_fee_in_usd,
        charge_per_employee_per_month_in_usd,

        -- Dates
        estimated_live_date_implementation,
        estimated_live_date_sales,
        actual_go_live_date,
        contract_date
    from paygroup_cases
)

select *
from final
