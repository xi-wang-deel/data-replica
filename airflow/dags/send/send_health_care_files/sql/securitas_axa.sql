-- CO
-- Daily
-- https://www.notion.so/deel/Enrollment-Report-Change-Report-d1f3e0f040c248e1a8cf20fdd78a125f
-- "bgarcia@sekuritas.com.co", "jdiaz@sekuritas.com.co", "giselle.hernandez@letsdeel.com", "mariana.escobar@deel.com", "zoe.allen@deel.com", "javier.villalobos@deel.com", "tom.inoue@deel.com"

select
    contract_oid as "Contract Oid",
    employee_legal_name as "Employee Name",
    employee_email as "Email",
    phone_number as "Phone Number",
    birth_date as "Birth Date",
    status as "Status",
    benefit_start_date as "Start Date",
    confirmed_benefit_end_date as "Confirmed End Date",
    company_name as "Company Name",
    health_plan as "Plan Name"
from benefits.dim_eor_healthcare_enrolments e
where 
    dbt_valid_to is null
    and employment_country = 'CO'
    and eor_type in ('deel', 'affiliate')
    and (health_provider ilike '%securitas%'
        or health_provider ilike '%axa%')
order by first_name, last_name
