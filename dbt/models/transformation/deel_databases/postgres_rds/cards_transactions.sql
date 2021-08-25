{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id, transactionCurrency, transactionAmount, timestamp, type, accountAmount, status, UserId
from {{ source('postgres_rds_cards', 'transactions') }}
