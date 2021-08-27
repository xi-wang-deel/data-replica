{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id, user_id, item_id as item_id_text, try_to_number(item_id) item_id_int, amount, contract_id, transaction_type, currency, created_at, deleted_at, repayment_id, advance_id
from {{ source('postgres_rds_public', 'transaction') }}
where deleted_at is null