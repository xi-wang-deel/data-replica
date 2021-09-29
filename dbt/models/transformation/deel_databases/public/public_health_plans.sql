{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id,
    health_plan_group_id,
    created_at,
    updated_at,
    name,
    currency,
    price
from {{ source('postgres_rds_public', 'health_plans') }}
where deleted_at is null
