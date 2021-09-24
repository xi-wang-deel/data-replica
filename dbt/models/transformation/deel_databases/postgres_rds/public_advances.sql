{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id, 
    ContractId as contract_id,
    ProfileId as contractor_id,
    createdAt as created_at,
    pendingAt as pending_at,
    updatedAt as updated_at,
    agreedAt as agreed_at,
    approvedAt as approved_at, 
    settledAt as settled_at,
    declinedAt as declined_at,
    status,
    dueDate as due_date,
    advanceAmount as advance_amount,
    discountAmount as discount_amount,
    discountRate as discount_rate,
    purchasedAmount as purchased_amount
from {{ source('postgres_rds_public', 'advances') }}
