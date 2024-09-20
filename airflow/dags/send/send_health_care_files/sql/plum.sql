-- Email daily (only if contains data, currently empty) 6am UK
-- monica.treat@deel.com, anthony@deel.com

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
    and employment_country = 'IN'
    and eor_type in ('deel', 'affiliate')
    and health_provider ilike '%plum%'
    and status = 'Active'
order by first_name, last_name
