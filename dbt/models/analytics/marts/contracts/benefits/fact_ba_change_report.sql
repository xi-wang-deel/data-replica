--fact_ba_change_report.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'benefits',
    tags = ['hourly', 'eor'],
) }}

-- For Enrolled Employees: Use data from Contract Personal Information. This view is more accurate as of Dec 2023.
-- For Dependents/Beneficiaries: Use data from base Benefits Change report.

with final as (

    select

        -- IDs
        ben.unique_key,
        ben.ba_contract_benefit_id,
        ben.contract_id,
        ben.contract_oid,
        ben.employee_id,

        -- Strings
        ben.union_table,
        ben.contract_type,
        ben.change_type,
        ben.change_event,
        ben.relation_type,
        coalesce(pii.first_name, ben.first_name) as first_name,
        coalesce(pii.last_name, ben.last_name) as last_name,
        coalesce(pii.gender, ben.gender) as gender,
        coalesce(pii.ssn, ben.social_security_number) as social_security_number,
        coalesce(pii.email, ben.email) as email,
        coalesce(pii.street, ben.address_line_1) as address_line_1,
        ben.address_line_2, -- This is null for employees
        coalesce(pii.city, ben.city) as city,
        coalesce(pii.state, ben.state) as state,
        coalesce(pii.zip, ben.zip) as zip,
        coalesce(pii.phone_number, ben.home_phone) as home_phone,
        ben.work_phone, -- This is null for employees
        coalesce(pii.job_title, ben.job_title) as job_title,
        ben.enrollment_status,
        ben.benefit_type,
        ben.employee_selected_provider_name,
        ben.is_employee_selected_provider_administered_by_deel,
        ben.employee_selected_provider_currency,
        ben.employee_selected_plan_name,
        ben.employee_contribution_type,
        ben.client_employee_contribution_type,
        ben.client_dependent_contribution_type,
        ben.beneficiary_type,
        ben.qle_event,
        ben.qle_status,
        coalesce(pii.salary_currency, ben.salary_currency) as salary_currency,

        -- Numerics
        coalesce(pii.salary, ben.salary) as salary,
        ben.employee_period_contribution,
        ben.client_total_contribution,
        ben.employee_total_contribution,
        ben.employee_contribution_value,
        ben.contribution_period,
        ben.client_period_contribution,
        ben.total_period_contribution,
        ben.total_annual_contribution,
        ben.client_employee_contribution_value,
        ben.client_dependent_contribution_value,
        ben.beneficiary_amount,
        ben.dependent_benefit_amount,

        -- Booleans
        ben.is_full_time_student,
        ben.is_tobacco_user,
        ben.has_disability,

        -- Dates
        coalesce(pii.dob, ben.birth_date) as birth_date,
        ben.benefit_effective_date,
        ben.benefit_end_date,
        ben.qle_date,

        -- Timestamps
        coalesce(pii.employment_start_date, ben.start_at) as employment_start,
        coalesce(pii.employment_end_date, ben.end_at) as employment_end,
        ben.created_at,
        ben.updated_at,
        ben.enrolled_at,
        ben.coverage_start_at,
        ben.billing_ended_at

    from {{ ref('int_ba_benefits_change_report') }} as ben
        left join {{ ref('stg_sensitive_internal__contract_personal_information') }} as pii
            on
                ben.contract_id = pii.contract_id
                and ben.relation_type = 'EMPLOYEE'
)

select *
from final
