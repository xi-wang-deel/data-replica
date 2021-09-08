{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id,
    EORContractId as eor_contract_id,
    createdAt as created_at,
    updatedAt as updated_at,
    totalMonths as total_months,
    monthsLeft as months_left,
    status
from {{ source('postgres_rds_public', 'depositaccruals') }} 
