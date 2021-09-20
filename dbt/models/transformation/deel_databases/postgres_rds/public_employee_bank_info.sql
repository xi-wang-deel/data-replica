{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id,
    EmployeeId as employee_profile_id,
    createdAt as created_at,
    updatedAt as updated_at,
    status,
    payload
from {{ source('postgres_rds_public', 'employeebankinfo') }}
where deletedAt is null
