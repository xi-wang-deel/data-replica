-- SFTP daily
-- 3am UK

select
    contract_oid as "Employee ID",
    birth_date as "Birth Date",
    street as "Street",
    zip as "Zip",
    city as "City",
    employment_country as "Country",
    first_name as "First Name",
    last_name as "Last Name",
    employee_email as "Email",
    coalesce(national_insurance_number, tax_payer_number) as "National Insurance Number",
    company_name as "Company Name",
    job_title as "Job Title",
    status as "Status",
    benefit_start_date as "Start Date",
    confirmed_benefit_end_date as "Confirmed End Date",
    health_plan as "Plan Name"
from dbt_eor.dim_eor_healthcare_enrolments e
where 
    dbt_valid_to is null
    and employment_country = 'GB'
    and eor_type in ('deel', 'affiliate')
    and health_provider ilike '%ben%'
    and dbt_valid_to is null
order by first_name, last_name