-- stg_netsuite_deel__customer

{{
  config(
    materialized = 'view',
    schema = 'netsuite',
    unique_key = 'customer_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as customer_id,
        split_part(externalid, ':', 2) as external_id,
        custentity_deel_legacy_id,

        -- Strings
        externalid as details_external_id,
        lower(split_part(externalid, ':', 1)) as external_id_type,
        altname as name,
        companyname as company_name,
        email,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

    from {{ source('netsuite2', 'customer') }}
    where
        _fivetran_deleted = false
        and date_deleted is null
)

select *
from final
