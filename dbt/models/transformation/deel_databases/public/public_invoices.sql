{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id, created_at, updated_at, amount, rates, currency, exchange_fee, root_invoice_id, reactivated_id, issued_at, type,
       payment_currency, user_id, team_id, contractor_id, paid_at, status, contract_id, internal_tx_id,
       deel_fee, payment_method, payment_method_fees, fee
from {{ source('postgres_rds_public', 'invoice') }}
where deleted_at is null