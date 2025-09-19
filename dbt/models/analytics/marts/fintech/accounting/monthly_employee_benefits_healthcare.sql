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
        reconciliation_case_description,
        group_description,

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
        allianz_net_amount_usd,
        number_of_duplicate_records,
        invoice_health_allowance_plan_cost,
        invoice_health_allowance_markup,
        invoice_net_amount,
        invoice_health_allowance_plan_cost_usd,
        invoice_health_allowance_markup_usd,
        invoice_net_amount_usd,
        private_medical_insurance,
        health__wellness_allowance,
        health__wellness_allowance_allowance,

        -- Booleans
        is_valid_contract_oid,
        is_allianz_contract_reconciled,
        is_invoice_contract_reconciled,
        is_invoice_allianz_reconciled,

        -- Dates
        reported_month,

        -- Timestamps
        fivetran_synced_at

    from {{ ref('int_monthly_employee_benefits_healthcare') }}
)

select *
from final
