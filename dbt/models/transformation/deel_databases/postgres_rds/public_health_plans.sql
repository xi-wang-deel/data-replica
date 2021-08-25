{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
id,
health_provider_id,
created_at,
updated_at,
name,
index
from {{ source('postgres_rds_public', 'health_plans') }}
where deleted_at is null
