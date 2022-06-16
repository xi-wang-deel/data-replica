-- Email daily 6am UK
-- @Maciej owns the current recipients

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
from dbt_eor.dim_eor_healthcare_enrolments
where 
    is_insurer_list = true
    and employment_country = 'CO'
    and eor_type in ('deel', 'affiliate')
    and (health_provider ilike '%securitas%'
        or health_provider ilike '%axa%')
