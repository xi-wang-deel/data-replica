{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id,
    eor_contract_id,
    created_at,
    updated_at,
    name,
    lower(status) as status,
    required_for_payroll,
    display_for_employee,
    display_for_client,
    context
from {{ source('postgres_rds_public', 'employee_onboarding_steps') }}
where deleted_at is null
