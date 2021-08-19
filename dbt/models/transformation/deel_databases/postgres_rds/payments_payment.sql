{{config(
    materialized = "table",
    schema = "postgres"
)}}

select id,  status, provider, client_ref, deteled_at
from {{ source('postgres_rds_payments', 'payment') }}
where deleted_at is null