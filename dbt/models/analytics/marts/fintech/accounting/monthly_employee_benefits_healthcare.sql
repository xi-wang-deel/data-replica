-- monthly_employee_benefits_healthcare

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        unique_key,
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
        is_numeric_contract_oid,

        -- Dates
        reported_month,

        -- Timestamps
        fivetran_synced_at

    from {{ ref('int_monthly_employee_benefits_healthcare') }}
)

select *
from final
