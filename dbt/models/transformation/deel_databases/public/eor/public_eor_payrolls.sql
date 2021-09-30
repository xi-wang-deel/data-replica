{{config(
    materialized = "view",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select
    id,
    EORContractId as eor_contract_id,
    PaymentCycleId as payment_cycle_id,
    status,
    "START" as "start",
    lock,
    end,
    createdAt as created_at,
    updatedAt as updated_at,
    netPayment as net_payment,
    modifierUserId as amendment_user_id,
    amended as is_amended
    
from {{ source('postgres_rds_public', 'payrolls') }}
where deletedAt is not null