{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select
    id as legal_entity_id,
    organizationid as organization_id,
    name as legal_entity_name,
    legaltype as legal_type,
    registrationnumber as registration_number,
    vatid as vat_id,
    isdeelshield as is_deel_shield,
    replace(address['country'], '"', '') country_code,
    replace(address['province'], '"', '') province,
    replace(address['city'], '"', '') city,
    createdAt as created_at
from
    --"RAW"."POSTGRES_RDS_PUBLIC"."LEGALENTITIES"
    {{ source('postgres_rds_public', 'legalentities') }}
where
    deletedat is null
