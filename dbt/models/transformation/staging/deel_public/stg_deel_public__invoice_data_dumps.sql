-- stg_deel_public__invoice_data_dumps.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as data_dump_id,
        invoiceid as invoice_id,

        -- Strings
        data['poNumber']::varchar as po_number,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'invoicedatadumps') }}
    where _fivetran_deleted = false
)

select *
from final
