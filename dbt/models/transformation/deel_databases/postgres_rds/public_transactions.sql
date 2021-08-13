{{config({
    "materialised": "table",
    "database": "transformation",
    "schema": "postgres_rds"
  })
}}

select *
from {{ source('postgres_rds', 'transaction') }}
where deleted_at is null;