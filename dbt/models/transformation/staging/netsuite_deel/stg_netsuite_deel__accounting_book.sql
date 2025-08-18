-- stg_netsuite_deel__accounting_book

{{
  config(
    materialized = 'view',
    schema = 'netsuite_deel',
    unique_key = 'accounting_book_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as accounting_book_id,
        name as accounting_book_name

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        -- Semi-structured data

    from {{ source('netsuite2', 'accountingbook') }}
    where _fivetran_deleted = false
)

select *
from final
