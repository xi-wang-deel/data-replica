{{config(
    materialized = "table",
    schema = "postgres",
    tags = ["postgres_rds"]
)}}

select id,  status, provider, client_ref, deteled_at
from {{ source('postgres_rds_payments', 'payment') }}
where deleted_at is null