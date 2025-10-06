-- stg_netsuite_deel__accounting_book_subsidiaries

{{
  config(
    materialized = 'view',
    schema = 'netsuite_deel',
    unique_key = 'fivetran_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['accountingbook', 'subsidiary']) }} as unique_key,
        accountingbook as accounting_book,
        currency as currency_id,
        primarybookcurrency as primary_currency_id,
        subsidiary as subsidiary_id

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

    from {{ source('netsuite2', 'accountingbooksubsidiaries') }}
    where _fivetran_deleted = false
)

select *
from final
