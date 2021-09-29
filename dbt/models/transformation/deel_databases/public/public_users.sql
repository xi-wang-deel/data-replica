{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id,
    email,
    createdAt as created_at,
    blocked as is_blocked,
    reasonblocked as reason_blocked
from {{ source('postgres_rds_public', 'users') }}