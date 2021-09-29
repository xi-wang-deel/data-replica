{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id,
    lower(type) as type,
    reference,
    lower(status) as status,
    createdAt as created_at
from {{ source('postgres_rds_accounting', 'integrations') }}
where 
    deletedAt is null
    and ServiceId = 34  -- prod
