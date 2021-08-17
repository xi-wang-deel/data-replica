{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "postgres_rds"
  })
}}

select id, oid, created_at, client_id, contract_type, country, effective_date, currency, status as contract_status
from {{ source('postgres_rds_public', 'contract') }}
where deleted_at is null