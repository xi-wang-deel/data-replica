-- Email monthly on the 25th and last day 6am UK
-- sia.mahajan@deel.com, Per.Lindstrom@soderbergpartners.se, titti.backlund@soderbergpartners.se

select
    contract_oid as "Contract Oid",
    employee_personal_id as "Employee Personal ID",
    social_security as "Social Security",
    first_name as "First Name",
    last_name as "Last Name",
    employee_email as "Email",
    street as "Street",
    city as "City",
    employment_country as "Country",
    zip as "Zip",
    phone_number as "Phone Number",
    salary as "Salary",
    currency as "Currency",
    salary_effective_at as "Salary Effective Date",
    true as "Fully Working",
    health_provider ilike '%Soderberg & Partners%' as "Additional Benefits Selected",
    status as "Status",
    benefit_start_date as "Start Date",
    confirmed_benefit_end_date as "Confirmed End Date"
from dbt_eor.dim_eor_healthcare_enrolments
where 
    dbt_valid_to is null
    and is_insurer_list = true
    and employment_country = 'SE'
    and eor_type in ('deel', 'affiliate')
    and eor_name = 'Deel SE'
