{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id, AdvanceId as advance_id, createdAt as created_at, deletedAt as deleted_at, rates, leftToPay as left_to_pay
from {{ source('postgres_rds_public', 'repayments') }}
where deleted_at is null