-- SFTP daily
-- 3am Canada

select
    1046 as client_id,
    contract_oid as employee_id,
    null as payroll_file_number,
    null as position_id,
    null as payroll_group,
    null as division_code,
    null as certificate_number,
    employee_email as email,
    null as alternate_email,
    first_name,
    middle_name,
    last_name,
    null as known_as,
    coalesce(gender, 'Unspecified') as gender,
    birth_date::date as birth_date,
    'en' as preferred_language,
    street as residential_address1,
    null as residential_address2,
    city as residential_city,
    case
        when residential_province = 'ON' then 'Ontario'
        when residential_province = 'QC' then 'Quebec'
        when residential_province = 'NS' then 'Nova Scotia'
        when residential_province = 'NB' then 'New Brunswick'
        when residential_province = 'MB' then 'Manitoba'
        when residential_province = 'BC' then 'British Columbia'
        when residential_province = 'PE' then 'Prince Edward Island'
        when residential_province = 'SK' then 'Saskatchewan'
        when residential_province = 'AB' then 'Alberta'
        when residential_province = 'NL' then 'Newfoundland and Labrador'
        else residential_province
    end as residential_province,
    residential_country,
    zip as residential_postal_code,
    case
        when working_province = 'ON' then 'Ontario'
        when working_province = 'QC' then 'Quebec'
        when working_province = 'NS' then 'Nova Scotia'
        when working_province = 'NB' then 'New Brunswick'
        when working_province = 'MB' then 'Manitoba'
        when working_province = 'BC' then 'British Columbia'
        when working_province = 'PE' then 'Prince Edward Island'
        when working_province = 'SK' then 'Saskatchewan'
        when working_province = 'AB' then 'Alberta'
        when working_province = 'NL' then 'Newfoundland and Labrador'
        else working_province
    end as working_province,
    working_country,
    right(phone_number, 10) as home_phone_number,
    null as mobile_phone_number,
    null as work_phone_number,
    benefit_start_date::date as first_hire_date,
    benefit_start_date::date as hire_date,
    employment_type,
    job_title as occupation_title,
    status,
    confirmed_benefit_end_date::date as termination_date,
    replace(replace(round(salary, 2)::text, '.', ''), ',', '') as annual_salary,
    salary_effective_at::date as salary_effective_date,
    company_name as benefit_class,
    concat(coalesce(legal_company_name_clean, ''), ' - ', coalesce(split_part(health_plan, ' ', 1), '')) as benefit_class,
    benefit_start_date::date as benefit_effective_date,
    confirmed_benefit_end_date::date as benefit_end_date,
    -- health_plan as plan_name,
    null as leave_date,
    null as rehire_date,
    null as smoker,
    null as disabled,
    null as tax_exempt,
    null as PHCC,
    null as bridge_coverage,
    null as coverage_coordination,
    null as insurer_name,
    null as policy_number,
    null as waive_health,
    null as waive_dental
from dbt_eor.dim_eor_healthcare_enrolments e
where 
    dbt_valid_to is null
    and employment_country = 'CA'
    and eor_type in ('deel', 'affiliate')
    and legal_company_name_clean != 'Deel Inc'
order by first_name, last_name