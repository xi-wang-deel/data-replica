{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    ContractId as contract_id,
    ContractRequirementId as contract_requirement_id,
    OwnerId as owner_profile_id,
    createdAt as created_at,
    updatedAt as updated_at,
    filename
from {{ source('postgres_rds_public', 'contractfiles') }}
