{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id, 
    oid, 
    created_at, 
    client_id,
    team_id,
    contractor_id, 
    contract_type, 
    country, 
    effective_date, 
    client_signed_at,
    contractor_signed_at,
    completed_at, 
    currency, 
    status as contract_status
from {{ source('postgres_rds_public', 'contract') }}
where deleted_at is null