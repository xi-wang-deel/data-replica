{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select id,
       name,
       ownerid as owner_id,
       country as country_code,
       organizationid as organization_id,
       ISDEELSHIELD as is_deel_shield,
       createdAt as created_at
from {{ source('postgres_rds_public', 'teams') }}