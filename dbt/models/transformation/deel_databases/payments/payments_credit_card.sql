{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id,
       date as created_at,
       interchange_fee,
       date as paid_at,
       reference,
       data,
       card,
       client,
       status,
       currency,
       settlement_currency
from {{ source('postgres_rds_payments', 'CreditCard') }}
