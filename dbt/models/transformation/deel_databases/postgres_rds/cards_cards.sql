{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id, UserId as user_id, type, expiration, createdAt as created_at, deletedAt as deleted_at, terminationDate as termination_date
from {{ source('postgres_rds_cards', 'cards') }}
