-- stg_deel_public_stream__sequencingbooks

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as sequencingbook_id,

        -- IDs
        organizationid,
        client_balance_transaction_id,
        profileid,
        invoiceid as invoice_id,
        deelinvoiceid,

        -- Strings
        prefix,
        "_meta/op" as meta_op,
        outputprefix as output_prefix,

        -- Numerics
        year,
        index as sequencing_book_index,

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data


        -- Other
        flow_published_at,
        createdat,
        deletedat,
        updatedat

    from {{ source('deel_public_stream', 'sequencingbooks_live') }}
    where meta_op != 'd'
)

select *
from final
