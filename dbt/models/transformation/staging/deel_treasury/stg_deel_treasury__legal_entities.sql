-- stg_deel_treasury__legal_entities

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as treasury_legal_entity_id,
        netsuite_id,
        ownedby as owner_user_id,
        platform_legal_entity_id as legal_entity_id,
        vatid as vat_id,
        -- Strings
        address,
        city,
        displayname as display_name,
        legalname as legal_name,
        country,
        state,
        taxcode as tax_code,
        -- Numerics
        zipcode as zip_code,

        -- Booleans
        -- Dates
        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_synced
        -- semi-structured data
    from {{ source('deel_treasury', 'deel_legal_entities') }}
    where
        not _fivetran_deleted
        and deletedat is null
)

select *
from final
