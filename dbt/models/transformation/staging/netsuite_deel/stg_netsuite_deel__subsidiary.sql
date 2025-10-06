-- stg_netsuite_deel__subsidiary.sql

{{
  config(
    materialized = 'view',
    schema = 'netsuite',
    unique_key = 'subsidiary_id',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as subsidiary_id,
        parent as subsidiary_parent_id,
        currency as subsidiary_currency_id,
        -- Strings
        country as subsidiary_country,
        fullname as subsidiary_full_name,
        legalname as subsidiary_legal_name,
        name as subsidiary_name

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

    from {{ source('netsuite2', 'subsidiary') }}
    where _fivetran_deleted = false
)

select *
from final
