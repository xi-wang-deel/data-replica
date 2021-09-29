{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id,
    IntegrationId as hr_integration_id,
    providerId as provider_id,
    reference as contractor_id,
    replace("GROUP", 'team:', '') as team_id,
    name,
    createdAt as created_at
from {{ source('postgres_rds_hr', 'employeemappings') }}
where deletedAt is null
