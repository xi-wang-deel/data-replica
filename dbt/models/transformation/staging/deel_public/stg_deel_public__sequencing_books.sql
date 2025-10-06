-- stg_deel_public__sequencing_books.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as sequencing_book_id,
        invoiceid as invoice_id,
        deelinvoiceid as deel_invoice_id,
        profileid as profile_id,

        -- Strings
        prefix,
        outputprefix as output_prefix,

        -- Numerics
        index as sequencing_book_index,
        year,
        -- Booleans
        -- Dates

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'sequencingbooks') }}
    where
        prefix != 'PINV' -- excluding pro formas
        and deletedat is null
        and _fivetran_deleted = false
)

select *
from final
