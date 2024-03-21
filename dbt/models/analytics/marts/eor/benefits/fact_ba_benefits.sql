-- fact_ba_benefits.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (

    select
        ba_contract_benefit_id,
        contract_id,
        contract_type,
        rejection_reason,
        status,
        client_selected_provider_id,
        client_selected_plan_id,
        benefit_type,
        client_selected_provider_name,
        is_client_selected_provider_administered_by_deel,
        provider_country,
        client_selected_provider_billing_period_rule,
        client_selected_provider_eligibility_rule,
        client_selected_provider_eligibility_value,
        client_selected_plan_name,
        client_selected_plan_policy_number,
        client_selected_plan_description,
        client_selected_plan_price_period,
        does_allow_dependents,
        is_hsa_compatible,
        cover_all,
        cover_dependents,
        employee_selected_provider_id,
        employee_selected_plan_id,
        employee_selected_provider_name,
        is_employee_selected_provider_administered_by_deel,
        employee_selected_plan_name,
        employee_selected_plan_policy_number,
        employee_selected_plan_description,
        employee_gender,
        employee_contribution_type,
        benefit_class,
        contribution_period,
        client_contribution_type,
        client_contribution_value,
        client_min_contribution,
        client_max_contribution,
        employee_period_contribution,
        client_period_contribution,
        employee_coverage_cost,
        dependents_coverage_cost,
        employee_total_contribution,
        employee_contribution_value,
        employee_max_contribution,
        employee_min_contribution,
        client_total_contribution,
        employee_age,
        is_employee_tobacco_user,
        has_employee_disability,
        confirmed_end_date_dd_mm_yyyy,
        created_at,
        ended_at,
        updated_at,
        enrolled_at,
        start_at,
        end_at,
        provider_custom_status,
        deleted_at,
        benefit_enrollment_window_starts_at,
        benefit_enrollment_window_ends_at,
        first_billing_at,
        coverage_start_at,
        billing_ended_at,
        has_admin_benefit_change,
        is_admin_benefit_change_pre_contract_start_date,
        is_insurer_list_3_months

    from {{ ref('int_ba_benefits') }}
)

select *
from final
