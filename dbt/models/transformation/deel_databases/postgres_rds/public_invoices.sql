{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "postgres_rds"
  })
}}

select id, created_at, amount, rates, currency, user_id, contractor_id, paid_at, status, contract_id, internal_tx_id, rates
from {{ source('postgres_rds_public', 'invoice') }}
where deleted_at is null