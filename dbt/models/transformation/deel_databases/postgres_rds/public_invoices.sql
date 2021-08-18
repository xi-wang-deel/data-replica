{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "postgres_rds"
  })
}}

select id, created_at, amount, rates, currency,
       payment_currency, user_id, contractor_id, paid_at, status, contract_id, internal_tx_id
from {{ source('postgres_rds_public', 'invoice') }}
where deleted_at is null