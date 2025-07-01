-- dim_eor_healthcare_enrolments.sql

{{ config(
    materialized = 'snapshot',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'benefits',
    tags = ['daily'],
    unique_key = 'primary_key',
    strategy = 'check',
    check_cols = ['contract_id', 'salary', 'salary_effective_at', 'benefit_start_date', 'confirmed_benefit_end_date', 'status', 'health_plan_id', 'health_plan', 'health_provider', 'residential_country_code', 'employee_email']
) }}

/*
IMPORTANT

For any future changes, remove 2023-03-16 dim_eor_healthcare_enrolments.sql from /airflow/dags/sql/adhoc
to clean it up
*/

-- DON'T FORGET: All necessary re-factors for other reports, i.e. Airflow

select
    -- All enrolments
    {{ dbt_utils.generate_surrogate_key(['ec.contract_id', 'baben.ba_contract_benefit_id']) }} as primary_key,
    ec.contract_id,
    ec.contract_oid,
    ec.eor_contract_id,
    null as health_plan_id,  -- numeric id deprecated with fact_ba_benefits
    ec.employment_country,
    ec.eor_type,
    ec.eor_name,
    ec.company_name as organization_name,
    baben.client_selected_provider_name as health_provider,
    baben.client_selected_plan_name as health_plan,
    baben.offered_or_contract_started_at as benefit_start_date,
    baben.offering_ended_or_contract_terminated_at as confirmed_benefit_end_date,
    baben.provider_custom_status as status,

    -- Personal details
    trim(ec.worker_name) as employee_legal_name,
    coalesce(iff(trim(p.first_name) = '', null, trim(p.first_name)), split_part(trim(ec.worker_name), ' ', 1)) as first_name,
    iff(trim(coninfo.middle_name) = '', null, trim(coninfo.middle_name)) as middle_name,
    coalesce(iff(trim(p.last_name) = '', null, trim(p.last_name)), split_part(trim(ec.worker_name), ' ', -1)) as last_name,
    p.birth_date,
    p.street,
    case
        when ec.employment_country = 'CA'
            then insert(replace(replace(upper(p.zip), ' ', ''), 'AB,', ''), 4, 0, ' ')
        else p.zip
    end as zip,
    p.city,
    p.email as employee_email,
    p.phone_number,
    ec.worker_job_title as job_title,
    coninfo.gender,
    coninfo.mother_last_name as mother_maiden_name,
    ec.employee_personal_id,
    coninfo.social_security,
    coninfo.national_insurance_number,
    coninfo.tax_payer_number,
    ec.employment_type,
    ec.compensation_currency as currency,
    ec.compensation_rate as salary,
    ec.compensation_effective_date as salary_effective_at,

    -- Dedupe
    baben.client_selected_plan_name as benefit_name,

    -- Sterling (Canada)
    coalesce(p.residential_province, ec.employment_state_final) as residential_province,
    p.residential_country as residential_country_code,
    coalesce(rescoun.name, ec.employment_country_common_name) as residential_country,
    coalesce(ec.employment_state_final, p.residential_province) as working_province,
    ec.employment_country_common_name as working_country,
    org.legal_company_name_clean,

    -- Unisure
    null as health_allowance, -- Deprecated
    null as health_setting_cover_all, -- Deprecated
    null as health_setting_cover_dependents -- Deprecated

from
    {{ ref('int_eor_contracts') }} as ec
    left join {{ ref('int_profile') }} as p
        on ec.worker_profile_id = p.profile_id
    left join {{ ref('int_ba_benefits') }} as baben
        on ec.contract_id = baben.contract_id
    left join {{ ref('dim_employee_contract_additional_info') }} as coninfo
        on ec.eor_employee_contract_id = coninfo.employee_contract_id
    left join {{ ref('stg_seeds_countries') }} as rescoun
        on p.residential_country = rescoun.alpha_2
    left join {{ ref('base_organization') }} as org
        on ec.organization_id = org.organization_id
where
    ec.is_fully_countersigned = true
    -- 1 is healthcare, 2 is pension
    and baben.benefit_type = 'HEALTHCARE'
