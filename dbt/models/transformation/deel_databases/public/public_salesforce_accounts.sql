{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

with base as(
    select
        id,
        createdat as created_at,
        updatedat as updated_at,
        accountid as account_id,
        organizationid as organization_id
    --from RAW.POSTGRES_RDS_PUBLIC.SALESFORCEACCOUNTS
    from {{ source('postgres_rds_public', 'salesforceaccounts') }}
    where deletedAt is null
    qualify ROW_NUMBER() over (partition by organization_id order by created_at desc) = 1
)

select
    base.id,
    base.created_at,
    base.updated_at,
    base.account_id,
    base.organization_id
from base
qualify ROW_NUMBER() over (partition by account_id order by organization_id asc) = 1
