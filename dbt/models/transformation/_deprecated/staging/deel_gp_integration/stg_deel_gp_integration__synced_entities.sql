-- stg_deel_gp_integration__synced_entities.sql

{{ config(
    materialized = 'view',
    schema = 'deel_gp_integration',
    unique_key = 'synced_entity_id',
    tags = ['hourly'],
    enabled = False
) }}


with final as (
    select

        -- IDs
        id as synced_entity_id,
        legal_entity_id,
        case when entity_type = 'CONTRACT' then entity_id end as contract_oid,
        icp_id,

        -- Strings
        lower(entity_type) as entity_type,
        lower(vendor) as vendor,
        country,

        -- Numerics
        -- Booleans

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_gp_integration', 'synced_entities') }}
    where _fivetran_deleted = false
)

select *
from final
