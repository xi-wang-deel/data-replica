{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id,
    country,
    state,
    type,
    title,
    description,
    legalStatus as legal_status,
    template,
    optional as is_optional,
    requiredForPayroll as is_required_for_payroll,
    requiredIn30days as is_required_in_30_days
from {{ source('postgres_rds_public', 'contractrequirements') }}
where deletedAt is null
