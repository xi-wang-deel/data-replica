{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "postgres_rds",
    "tags": ["postgres_rds_dimensions"]
  })
}}

select id, email, name, country
from {{ source('postgres_rds_public', 'profile') }}
where deleted_at is null
and profile_type = 'contractor'