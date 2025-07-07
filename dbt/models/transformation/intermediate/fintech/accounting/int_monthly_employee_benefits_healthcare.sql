-- int_monthly_employee_benefits_healthcare

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['daily']
  )
}}

with stg_monthly_employee_benefits_healthcare as ( /*date spine, all accounts for EOM*/
    select
        contract_oid,
        employee_name,
        health_insurance_provider_name,
        health_insurance_plan_name,
        country_prefix,
        country,
        number_of_dependents_on_plan,
        employee_coverage_cost_usd,
        adult_dependent_coverage_cost_usd,
        child_dependent_coverage_cost_usd,
        count(*) - 1 as number_of_duplicate_records,
        reported_month,
        fivetran_synced_at
    from {{ ref('stg_google_sheets_deel__monthly_employee_benefits_healthcare') }}
    group by all
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['contract_oid', 'reported_month', 'health_insurance_provider_name', 'health_insurance_plan_name']) }} as unique_key,
        contract_oid,

        -- Strings
        employee_name,
        health_insurance_provider_name,
        health_insurance_plan_name,
        country_prefix,
        country,

        -- Numerics
        number_of_dependents_on_plan,
        employee_coverage_cost_usd,
        adult_dependent_coverage_cost_usd,
        child_dependent_coverage_cost_usd,
        number_of_duplicate_records,

        -- Booleans
        regexp_like(contract_oid, '^[0-9]+$') as is_numeric_contract_oid,

        -- Dates
        reported_month,

        -- Timestamps
        fivetran_synced_at
        -- Semi-structured data
    from stg_monthly_employee_benefits_healthcare
)

select *
from final
