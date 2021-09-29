{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id,
    IntegrationId as accounting_integration_id,
    providerId as provider_id,
    reference as contractor_id,
    replace("GROUP", 'team:', '') as team_id,
    name,
    currency
from {{ source('postgres_rds_accounting', 'vendors') }}
