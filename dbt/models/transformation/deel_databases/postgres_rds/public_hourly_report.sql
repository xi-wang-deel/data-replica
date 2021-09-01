{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id, invoice_id, contract_id, type, status, total, deel_commission, created_at, amount
from {{ source('postgres_rds_public', 'hourly_report') }}
where deleted_at is null
