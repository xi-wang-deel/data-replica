{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id, currency, amount, paid, description, CardId as card_id, createdAt as created_at, deletedAt as deleted_at, paymentDate as payment_date
from {{ source('postgres_rds_cards', 'fees') }}
