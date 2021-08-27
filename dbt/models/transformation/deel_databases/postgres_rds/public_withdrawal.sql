{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id, internal_tx_id, paid_at, rates, status, payment_method, revenue, payload, used_psp
from {{ source('postgres_rds_public', 'withdrawal') }}
