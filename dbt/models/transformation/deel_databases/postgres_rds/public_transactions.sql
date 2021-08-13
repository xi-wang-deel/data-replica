{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "postgres_rds"
  })
}}

select id, user_id, amount, contract_id
from {{ source('postgres_rds_public', 'transaction') }}
where deleted_at is null