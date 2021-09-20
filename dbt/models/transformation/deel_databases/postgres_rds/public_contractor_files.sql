{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    ProfileId as profile_id,
    RequirementId as contract_requirement_id,
    createdAt as created_at,
    filename
from {{ source('postgres_rds_public', 'contractorfiles') }}
