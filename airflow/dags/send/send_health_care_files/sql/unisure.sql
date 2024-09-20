-- FTP daily
-- 3am Canada

select
    contract_oid as "Employee ID",
    employee_email as "Email",
    first_name as "First Name",
    last_name as "Last Name",
    gender as "Gender",
    birth_date as "Birth Date",
    working_province as "Working Province",
    employment_country as "Working Country",
    employment_country as "Residential Country",
    working_province as "Residential Province",
    city as "Residential City",
    street as "Residential Address 1",
    zip as "Residential Postcode",
    benefit_start_date as "First Hire Date",
    status as "Status",
    confirmed_benefit_end_date as "Termination Date",
    currency as "Currency",
    salary as "Base Renumeration (Salary)",
    health_allowance as "Health Allowance",
    health_setting_cover_all as "Cover 100% Health Cost",
    health_setting_cover_dependents as "Cover 100% Dependents",
    company_name as "Benefit Class",
    benefit_start_date as "Benefit Start Date",
    confirmed_benefit_end_date as "Benefit End Date",
    confirmed_benefit_end_date as "Salary End Date",
    null as "Inactive Date",
    null as "Rehire Date"
from benefits.dim_eor_healthcare_enrolments e
where 
    dbt_valid_to is null
    and eor_type in ('deel', 'affiliate')
    and health_provider ilike '%unisure%'
order by first_name, last_name
