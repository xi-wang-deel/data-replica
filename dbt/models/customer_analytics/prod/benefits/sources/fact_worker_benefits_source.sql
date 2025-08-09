-- fact_worker_benefits_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_benefits',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with final as (

    select
        unique_key,
        benefit_id,
        contract_oid as contract_id,
        deel_people_id,
        organization_uuid as organization_id,
        legal_entity_id,
        group_id,
        currency,
        contract_category,
        benefit_name,
        employee_provider_name,
        employee_plan_name,
        benefit_plan_year,
        preferred_full_name,
        employee_status,
        enrolment_status,
        last_ingest_at,
        payroll_month_total_cost_of_plan,
        payroll_month_contribution_by_client,
        payroll_month_contribution_by_employee,
        standard_monthly_contribution_by_client,
        standard_monthly_contribution_by_employee,
        standard_total_monthly_cost_of_plan,
        contract_country_code,
        number_of_dependents_on_plan,
        change_type,
        qle_type,
        qle_date,
        qle_status,
        is_employee_tobacco_user,
        has_employee_disability,
        employee_contribution_period,
        employee_period_contribution,
        client_period_contribution,
        employee_total_contribution,
        client_total_contribution,
        employee_coverage_cost,
        dependents_coverage_cost,
        employee_rejection_reason,
        is_current_open_enrollment
    from
        {{ ref('ddd_int_worker_benefits') }}
)

select *
from final
