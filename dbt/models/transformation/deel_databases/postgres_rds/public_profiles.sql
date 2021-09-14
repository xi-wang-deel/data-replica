{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id,
       created_at,
       updated_at,
       email,
       name,
       profile_type,
       country
from {{ source('postgres_rds_public', 'profile') }}