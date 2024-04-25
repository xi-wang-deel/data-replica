-- AU
-- Weekly on mondays
-- https://www.notion.so/deel/Enrollment-Report-Change-Report-d1f3e0f040c248e1a8cf20fdd78a125f
-- "manouri.Adikaram@honan.com.au", "michael.atta@honan.com.au", "julia.mateos@deel.com", "simon@deel.com", "gary.heng@deel.com", "mohamed.tantawy@deel.com", "tom.inoue@deel.com"

select
    contract_oid,
    first_name,
    last_name,
    birth_date as employee_dob,
    employee_email,
    phone_number,
    employment_country,
    company_name,
    status,
    benefit_start_date as start_date,
    confirmed_benefit_end_date as end_date,
    health_plan as plan_name
from dbt_eor.dim_eor_healthcare_enrolments e
where 
    dbt_valid_to is null
    and employment_country = 'AU'
    and eor_type in ('deel', 'affiliate')
    and health_provider ilike '%GU Health%'
order by first_name, last_name