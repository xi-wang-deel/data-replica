{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select
    id,
    createdat as created_at,
    updatedat as updated_at,
    accountid as account_id,
    organizationid as organization_id,
    industry
--from RAW.POSTGRES_RDS_PUBLIC.SALESFORCEACCOUNTS
from {{ source('postgres_rds_public', 'salesforceaccounts') }}
where deletedAt is null
qualify ROW_NUMBER() over (partition by organization_id order by created_at desc) = 1