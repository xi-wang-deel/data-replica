{{config(
    materialized = "view",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id,
    EORContractId as eor_contract_id,
    EmployeeId as employee_profile_id,
    "FROM" as "from",
    "TO" as "to",
    file as filename,
    createdAt as created_at,
    updatedAt as updated_at,
    lower(status) as status,
    rejectedById as rejected_by_user_id,
    rejectedAt as rejected_at,
    rejectReason as rejected_reason,
    uploaderId as uploader_user_id,
    uploadedAt as uploaded_at
from {{ source('postgres_rds_public', 'payslips') }}
where deletedAt is not null
