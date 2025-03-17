-- stg_netsuite_deel__currencies.sql

{{
  config(
    materialized = 'view',
    schema = 'netsuite',
    unique_key = 'currency_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as currency_id,

        -- Strings
        name as currency_name,
        symbol,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

    from {{ source('netsuite2', 'currency') }}
    where _fivetran_deleted = false
)

select *
from final
