{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "postgres_rds"
  })
}}

select id, user_id, item_id as item_id_text, try_to_number(item_id) item_id_int,
       amount, contract_id, transaction_type, currency
from {{ source('postgres_rds_public', 'transaction') }}
where deleted_at is null