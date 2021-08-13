{{config({
    "materialised": "table",
    "database": "transformation",
    "schema": "postgres_rds"
  })
}}

select *
from {{ source('postgres_rds', 'contract') }}
where deleted_at is null;