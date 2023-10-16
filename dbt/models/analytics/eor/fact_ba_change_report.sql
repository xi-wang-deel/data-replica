--fact_ba_change_report.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor'],
    persist_docs={"relation": true, "columns": true}
) }}

with final as (

    select

        union_table,
        ba_contract_benefit_id,
        contract_id,
        contract_type,
        created_at,
        change_type,
        employee_id,
        contract_oid,
        relation_type,
        first_name,
        last_name,
        gender,
        birth_date,
        social_security_number,
        email,
        address_line_1,
        address_line_2,
        city,
        state,
        zip,
        home_phone,
        work_phone,
        is_full_time_student,
        is_tobacco_user,
        has_disability,
        start_at as employment_start,
        end_at as employment_end,
        job_title,
        salary,
        salary_currency,
        enrollment_status,
        benefit_effective_date,
        benefit_end_date,
        benefit_type,
        employee_selected_provider_name,
        employee_selected_plan_name,
        employee_period_contribution,
        employee_total_contribution,
        employee_contribution_value,
        employee_contribution_type,
        contribution_period,
        client_period_contribution,
        total_period_contribution,
        client_employee_contribution_type,
        client_dependent_contribution_type,
        client_employee_contribution_value,
        client_dependent_contribution_value,
        beneficiary_type,
        beneficiary_amount,
        qle_event,
        qle_date,
        qle_status

    from {{ ref('int_ba_benefits_change_report') }}
)

select *
from final
