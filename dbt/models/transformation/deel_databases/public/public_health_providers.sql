{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id,
    created_at,
    updated_at,
    name,
    home_page_url
from {{ source('postgres_rds_public', 'health_providers') }}
where deleted_at is null
