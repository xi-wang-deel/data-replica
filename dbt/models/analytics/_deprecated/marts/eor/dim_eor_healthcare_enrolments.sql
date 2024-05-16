-- dim_eor_healthcare_enrolments.sql

{{ config(
    materialized = 'snapshot',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['daily'],
    unique_key = 'primary_key',
    strategy = 'check',
    check_cols = ['contract_id', 'salary', 'salary_effective_at', 'benefit_start_date', 'confirmed_benefit_end_date', 'status', 'health_plan_id', 'health_plan', 'health_provider', 'residential_country_code', 'employee_email'],
    enabled = False
) }}

/*
IMPORTANT

For any future changes, remove 2023-03-16 dim_eor_healthcare_enrolments.sql from /airflow/dags/sql/adhoc
to clean it up
*/

select
    -- All enrolments
    {{ dbt_utils.generate_surrogate_key(['c.contract_id', 'baben.ba_contract_benefit_id']) }} as primary_key,
    c.contract_id,
    c.contract_oid,
    ec.eor_contract_id,
    null as health_plan_id,  -- numeric id deprecated with fact_ba_benefits
    ec.employment_country,
    eor.eor_type,
    eor.eor_name,
    org.name as company_name,
    baben.client_selected_provider_name as health_provider,
    baben.client_selected_plan_name as health_plan,
    baben.start_at as benefit_start_date,
    baben.end_at as confirmed_benefit_end_date,
    baben.provider_custom_status as status,
    -- Personal details
    trim(ec.employee_legal_name) as employee_legal_name,
    coalesce(iff(trim(p.first_name) = '', null, trim(p.first_name)), split_part(trim(ec.employee_legal_name), ' ', 1)) as first_name,
    iff(trim(coninfo.middle_name) = '', null, trim(coninfo.middle_name)) as middle_name,
    coalesce(iff(trim(p.last_name) = '', null, trim(p.last_name)), split_part(trim(ec.employee_legal_name), ' ', -1)) as last_name,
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
    ec.job_title,
    coninfo.gender,
    coninfo.mother_last_name as mother_maiden_name,
    ec.employee_personal_id,
    coninfo.social_security,
    coninfo.national_insurance_number,
    coninfo.tax_payer_number,
    ec.employment_type,
    c.compensation_currency as currency,
    ec.salary,
    ec.salary_effective_at,

    -- Dedupe
    baben.client_selected_plan_name as benefit_name,

    -- Sterling (Canada)
    coalesce(p.residential_province, ec.employment_state) as residential_province,
    p.residential_country as residential_country_code,
    coalesce(rescoun.name, coun.name) as residential_country,
    coalesce(ec.employment_state, p.residential_province) as working_province,
    coun.name as working_country,
    org.legal_company_name_clean,
    -- Unisure
    ec.health_allowance,
    ec.health_setting_cover_all,
    ec.health_setting_cover_dependents

from
    {{ ref('fact_eor_contracts') }} as ec
    left join {{ ref('dim_eors') }} as eor
        on ec.eor_id = eor.eor_id
    left join {{ ref('int_contracts') }} as c
        on ec.contract_id = c.contract_id
    left join {{ ref('int_contracts') }} as empc
        on ec.employee_contract_id = empc.contract_id
    left join {{ ref('dim_profile') }} as p
        on ec.employee_profile_id = p.profile_id
    left join {{ ref('dim_organization') }} as org
        on c.organization_id = org.organization_id
    left join {{ ref('fact_ba_benefits') }} as baben
        on baben.contract_id = ec.contract_id
    left join {{ ref('eor_termination_flows') }} as term
        on
            ec.eor_contract_id = term.eor_contract_id
            and term.status != 'CANCELLED'
            and term.cancelled_at is null
    left join {{ ref('dim_employee_contract_additional_info') }} as coninfo
        on empc.contract_id = coninfo.employee_contract_id
    left join {{ ref('dim_country') }} as coun
        on ec.employment_country = coun.alpha_2
    left join {{ ref('dim_country') }} as rescoun
        on p.residential_country = rescoun.alpha_2
where
    ec.is_fully_countersigned = true
    -- 1 is healthcare, 2 is pension
    and baben.benefit_type = 'HEALTHCARE'
