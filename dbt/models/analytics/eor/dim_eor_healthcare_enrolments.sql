-- dim_eor_healthcare_enrolments.sql

{{ config(
    materialized = 'snapshot',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['daily'],
    unique_key = 'primary_key',
    strategy = 'check',
    check_cols = ['contract_id', 'salary', 'salary_effective_at', 'benefit_start_date', 'confirmed_benefit_end_date', 'status', 'health_plan_id', 'health_plan', 'health_provider', 'residential_country_code', 'employee_email'],
) }}

/*
IMPORTANT

For any future changes, remove 2023-03-16 dim_eor_healthcare_enrolments.sql from /airflow/dags/sql/adhoc
to clean it up
*/

select
    -- All enrolments
    {{ dbt_utils.surrogate_key(['c.contract_id', 'bp.name']) }} as primary_key,
    c.contract_id,
    c.contract_oid,
    ec.eor_contract_id,
    ecb.client_selected_plan_id as health_plan_id,
    ec.employment_country,
    eor.eor_type,
    eor.eor_name,
    org.name as company_name,
    bp.name as health_provider,
    pp.name as health_plan, 
    coalesce(ec.actual_start_date, c.effective_date) as benefit_start_date,
    case
        when c.completion_date < current_date() then {{ dbt_least(['ecb.ended_at', 'term.end_date', 'c.completed_at', 'c.completion_date']) }}
        else {{ dbt_least(['ecb.ended_at', 'term.end_date', 'c.completed_at']) }}
    end as confirmed_benefit_end_date,
    c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment', 'completed', 'cancelled', 'user_cancelled') as is_insurer_list,
    case
        when confirmed_benefit_end_date <= current_date() then 'Terminated'
        when c.status in ('in_progress', 'processing_payment') then 'Active'
        when (c.status in ('completed', 'cancelled', 'user_cancelled')
            or confirmed_benefit_end_date <= current_date()) then 'Terminated'
        else 'Inactive'
    end as status,
    -- Personal details
    trim(ec.employee_legal_name) as employee_legal_name,
    coalesce(iff(trim(p.first_name) = '', null, trim(p.first_name)), split_part(trim(ec.employee_legal_name), ' ', 1)) as first_name,
    iff(trim(coninfo.middle_name) = '', null, trim(coninfo.middle_name)) as middle_name,
    coalesce(iff(trim(p.last_name) = '', null, trim(p.last_name)), split_part(trim(ec.employee_legal_name), ' ', -1)) as last_name,
    p.birth_date,
    p.street,
    case
        when ec.employment_country = 'CA' then
            insert(replace(replace(upper(p.zip), ' ', ''), 'AB,', ''), 4, 0, ' ')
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
    c.currency,
    ec.salary,
    ec.salary_effective_at,

    -- Dedupe
    bp.name as benefit_name,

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
    {{ ref('fact_eor_contracts') }} ec
    left join {{ ref('dim_eors') }} eor
        on ec.eor_id = eor.eor_id
    left join {{ ref('fact_contracts') }} c
        on ec.contract_id = c.contract_id
    left join {{ ref('fact_contracts') }} empc
        on ec.employee_contract_id = empc.contract_id
    left join {{ ref('dim_profile') }} p
        on ec.employee_profile_id = p.profile_id
    left join {{ ref('dim_organization') }} org
        on c.organization_id = org.organization_id
    left join {{ ref('fact_eor_contract_benefits') }} ecb
        on ec.eor_contract_id = ecb.eor_contract_id
        and ecb.client_selected_plan_id is not null
    left join {{ ref('dim_provider_plans') }} pp
        on ecb.client_selected_plan_id = pp.provider_plan_id
    left join {{ ref('dim_benefit_providers') }} bp
        on pp.benefit_provider_id = bp.benefit_provider_id
    left join {{ ref('dim_benefits') }} ben
        on bp.benefit_id = ben.benefit_id
    left join {{ ref('eor_termination_flows') }} term
        on ec.eor_contract_id = term.eor_contract_id
        and term.status != 'CANCELLED'
        and term.cancelled_at is null
    left join {{ ref('dim_employee_contract_additional_info') }} coninfo
        on empc.contract_id = coninfo.employee_contract_id
    left join {{ ref('dim_country') }} coun
        on ec.employment_country = coun.alpha_2
    left join {{ ref('dim_country') }} rescoun
        on p.residential_country = rescoun.alpha_2
where 
    ec.is_fully_countersigned = true
    and is_insurer_list = true
    -- 1 is healthcare, 2 is pension
    and (ben.benefit_id = 1
        or ben.benefit_id is null)
