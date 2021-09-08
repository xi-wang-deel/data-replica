{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id, 
    contractid as contract_id, 
    employeecontractid as employee_contract_id, 
    employeeid as employee_profile_id, 
    EORId as eor_id,
    healthplanid as health_plan_id,
    createdat as created_at, 
    updatedat as updated_at,
    quoterequestedat as quote_requested_at,
    quoterespondedat as quote_responded_at,
    startdate as start_date,
    exclusivityend as exclusivity_end,
    employmentcountry as employment_country, 
    employmentstate as employment_state,
    firstmonthemployercost as first_month_employer_cost, 
    firstmonthsalary as first_month_salary, 
    signingbonus as signing_bonus,
    depositmonths as deposit_months, 
    workvisa as has_work_visa, 
    quote
from {{ source('postgres_rds_public', 'eorcontracts') }}
