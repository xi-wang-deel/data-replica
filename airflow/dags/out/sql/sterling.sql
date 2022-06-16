-- SFTP daily
-- 3am Canada

select
    contract_oid as "employee_Id",
    null as payroll_file_number,
    null as position_id,
    employee_email as email,
    first_name,
    null as middle_name,
    last_name,
    null as known_as,
    gender,
    birth_date,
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
    working_country as residential_country,
    working_province as residential_province,
    city as residential_city,
    street as residential_address1,
    zip as residential_postcode,
    right(phone_number, 10) as home_phone_number,
    null as mobile_phone_number,
    benefit_start_date as first_hire_date,
    benefit_start_date as hire_date,
    employment_type,
    job_title as occupation,
    status,
    confirmed_benefit_end_date as termination_date,
    replace(replace(round(salary, 2)::text, '.', ''), ',', '') as annual_salary,
    null as payroll_group,
    company_name as benefit_class,
    health_plan as plan_name,
    benefit_start_date as benefit_effective_date,
    confirmed_benefit_end_date as benefit_end_date,
    salary_effective_at as salary_effective_date,
    null as inactive_date,
    null as smoker,
    null as disabled,
    null as tax_exempt,
    null as division_code
from dbt_eor.dim_eor_healthcare_enrolments
where 
    is_insurer_list = true
    and employment_country = 'CA'
    and eor_type in ('deel', 'affiliate')
    and legal_company_name_clean != 'Deel Inc'
