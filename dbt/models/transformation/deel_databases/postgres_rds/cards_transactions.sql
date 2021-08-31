{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id, transactionCurrency as transaction_currency, transactionAmount as transaction_amount, timestamp, type, accountAmount as account_amount, status, UserId as user_id, authCode as auth_code
from {{ source('postgres_rds_cards', 'transactions') }}
