{{config({
    "materialised": "table",
    "database": "transformation",
    "schema": "postgres_rds"
  })
}}

select *
from {{ source('postgres_rds', 'invoice') }}
where deleted_at is null;