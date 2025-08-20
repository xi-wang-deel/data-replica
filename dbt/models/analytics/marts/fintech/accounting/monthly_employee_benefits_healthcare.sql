-- monthly_employee_benefits_healthcare

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        contract_oid,
        contract_id,

        -- Strings
        employee_name,
        health_insurance_provider_name,
        health_insurance_plan_name,
        country_prefix,
        country,
        eor_legal_name,
        match_case_description,

        -- Numerics
        number_of_dependents_on_plan,
        number_of_adult_dependents_on_plan,
        number_of_child_dependents_on_plan,
        employee_coverage_cost_usd,
        adult_dependent_coverage_cost_usd,
        child_dependent_coverage_cost_usd,
        full_contract_coverage_cost_usd,
        allianz_total_cost_usd,
        allianz_fee_usd,
        number_of_duplicate_records,
        exchange_rate,
        invoice_health_allowance_plan_cost,
        invoice_health_allowance_markup,

        -- Booleans
        is_valid_contract_oid,

        -- Dates
        reported_month,
        effective_date,

        -- Timestamps
        fivetran_synced_at

    from {{ ref('int_monthly_employee_benefits_healthcare') }}
)

select *
from final
