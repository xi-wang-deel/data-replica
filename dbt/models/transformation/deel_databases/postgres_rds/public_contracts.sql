{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "postgres_rds"
  })
}}

select id, created_at, client_id, creator_id, contract_type, country, effective_date, currency, status
from {{ source('postgres_rds_public', 'contract') }}
where deleted_at is null