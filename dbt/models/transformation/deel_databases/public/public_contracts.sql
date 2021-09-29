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
    state,
    effective_date, 
    client_signed_at,
    contractor_signed_at,
    case 
        when status in ('in_progress', 'processing_payment', 'waiting_for_client_payment') then null
        else coalesce(completed_at, completion_date) 
    end as completed_at,
    completion_date,
    currency,
    status as contract_status
from {{ source('postgres_rds_public', 'contract') }}
where deleted_at is null
