-- MX
-- Weekly on mondays
-- https://www.notion.so/deel/Enrollment-Report-Change-Report-d1f3e0f040c248e1a8cf20fdd78a125f
-- "cdelariva@interesse.com.mx", "vcervantes@interesse.com.mx", "madeleine.solares@deel.com", "mariana.escobar@deel.com", "nicolas.loterstein@deel.com", "tom.inoue@deel.com"

select
    contract_oid as "Contract Oid",
    last_name as "Last Name",
    mother_maiden_name as "Mother's Maiden Name",
    first_name as "First Name",
    employee_email as "Email",
    birth_date as "Birth Date",
    to_char(birth_date, 'DD-MM-YYYY') as "Birth Date (dd-mm-yyyy)",
    status as "Status",
    to_char(benefit_start_date, 'DD-MM-YYYY') as "Start Date (dd-mm-yyyy)",
    to_char(confirmed_benefit_end_date, 'DD-MM-YYYY') as "Confirmed End Date (dd-mm-yyyy)",
    company_name as "Company Name",
    health_plan as "Plan Name"
from dbt_eor.dim_eor_healthcare_enrolments e
where 
    dbt_valid_to is null
    and employment_country = 'MX'
    and eor_type in ('deel', 'affiliate')
    and (health_provider ilike '%interesse%'
        or health_provider ilike '%metlife%')
order by first_name, last_name