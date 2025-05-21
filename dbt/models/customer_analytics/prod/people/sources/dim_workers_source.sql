-- dim_workers_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd', 'ddd_source']
    )
}}

with hris_employees as (
    select *
    from {{ ref('ddd_int_workers') }}
),

direct_report_count as ( -- Counts the number of direct reports per Manager
    select
        he.manager_deel_people_id,
        count(distinct he.deel_people_id) as direct_reports_count
    from hris_employees as he
    where
        he.manager_worker_id is not null
        and he.start_date < current_date
        and (
            coalesce(he.termination_end_date, he.end_date) is null
            or coalesce(he.termination_end_date, he.end_date) > current_date
        )
    group by all
),

final as (
    select
        -- IDs
        he.deel_people_id,
        he.worker_id,
        he.hris_employment_id,
        he.client_legal_entity_id,
        he.organization_uuid as organization_id,
        he.group_id,
        he.manager_user_id,
        he.external_id,
        he.contract_oid as contract_id,
        he.slack_user_id,
        he.user_id,

        -- Identity Fields
        he.preferred_first_name,
        he.preferred_last_name,
        he.preferred_full_name,
        he.legal_first_name,
        he.legal_middle_name,
        he.legal_last_name,
        he.work_email,
        he.date_of_birth,
        he.nationality_country_code,
        he.nationality_country_name,

        -- Contact Details
        he.phone_number,
        he.email as personal_email,

        -- Location Fields
        he.full_postal_address,
        he.full_contract_address,
        he.full_address,
        he.street,
        he.state_province,
        he.city,
        he.zip_code,
        he.country as residence_country_code,
        he.contract_country_code,
        he.work_location,
        he.department,

        -- Demographics
        he.gender,
        he.ethnicity,
        he.pronouns,
        he.disability_status,
        he.neurodiversity,
        he.religious_beliefs,
        he.veteran_status,
        he.sexual_orientation,

        -- Contract
        he.contract_type,
        c.contract_category,
        he.contract_created_at,
        he.start_date,
        he.contract_start_date,
        he.end_date,
        he.worker_status,
        he.contract_status,
        he.contract_url,
        he.contract_scope,
        he.seniority,
        he.job_title,
        c.group_name,
        c.payroll_department,
        c.payroll_division,
        he.employee_type,

        -- Compensation
        he.compensation_currency,
        he.compensation_scale,
        he.compensation_rate,
        he.annualized_compensation_estimated,

        -- Org Chart
        he.manager_preferred_name,
        he.manager_first_name,
        he.manager_last_name,
        he.manager_work_email,
        he.manager_worker_id,
        drc.direct_reports_count,
        coalesce(drc.direct_reports_count >= 1, false) as is_manager,

        -- Work
        he.is_worker_active,
        he.tenure_days,
        he.tenure_months,
        he.tenure_years,

        -- Hire

        -- Payslips

        -- Termination
        -- Putting termination information in a dim_terminations table instead

        -- Work Location
        he.timezone,

        -- Custom Fields
        he.custom_fields,
        he.org_structures

    from hris_employees as he
        left join direct_report_count as drc
            on he.deel_people_id = drc.manager_deel_people_id
        left join {{ ref('ddd_int_worker_contracts') }} as c
            on he.contract_oid = c.contract_oid
    where he.organization_uuid is not null
)

select *
from final
