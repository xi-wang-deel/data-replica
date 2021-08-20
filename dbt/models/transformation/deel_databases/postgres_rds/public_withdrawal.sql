{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id, internal_tx_id, paid_at, rates
from {{ source('postgres_rds_public', 'withdrawal') }}
where deleted_at is null