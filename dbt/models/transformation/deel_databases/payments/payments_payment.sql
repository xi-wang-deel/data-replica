{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id, status, provider, client_ref, fees
from {{ source('postgres_rds_payments', 'payment') }}
where deleted_at is null