{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id,
    EORContractId as eor_contract_id,
    InvoiceId as invoice_id,
    createdAt as created_at,
    updatedAt as updated_at,
    due
from {{ source('postgres_rds_public', 'deposits') }} 
where deletedAt is null

