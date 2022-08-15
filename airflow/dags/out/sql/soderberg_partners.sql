-- SE
-- Monthly on the 25th
-- https://www.notion.so/deel/Enrollment-Report-Change-Report-d1f3e0f040c248e1a8cf20fdd78a125f
-- "titti.backlund@soderbergpartners.se", "Per.Lindstrom@soderbergpartners.se", "klas.lovius@deel.com", "alexander@deel.com", "mohamed.tantawy@deel.com", "yonit.menashe@letsdeel.com", "ljubica.andjelic@deel.com", "tom.inoue@deel.com"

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
from dbt_eor.dim_eor_healthcare_enrolments e
where 
    dbt_valid_to is null
    and employment_country = 'SE'
    and eor_type in ('deel', 'affiliate')
    and eor_name = 'Deel SE'
order by first_name, last_name