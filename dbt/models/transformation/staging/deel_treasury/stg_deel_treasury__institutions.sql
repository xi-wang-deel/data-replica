-- stg_deel_treasury__institutions.sql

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
        id as financial_institution_id,
        -- Strings
        country,
        address,
        city,
        type,
        legalname as legal_name,
        provider,
        state,
        -- Numerics
        zipcode as zip_code,
        -- Booleans
        -- Dates
        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_synced
        -- Semi-structured data
    from {{ source('deel_treasury', 'financial_institutions') }}
    where not _fivetran_deleted
)

select *
from final
