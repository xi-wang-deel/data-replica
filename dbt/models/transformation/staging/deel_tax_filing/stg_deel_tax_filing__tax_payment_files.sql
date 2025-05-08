-- stg_deel_tax_filing__tax_payment_files

{{
  config(
    materialized = 'view',
    schema = 'deel_tax_filing',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as tax_payment_file_id,

        -- Strings
        zip_file,
        experience_type,
        status,
        payment_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,
        created_at,
        updated_at,

        -- Semi-structured data
        files,
        error

        -- Other

    from {{ source('deel_tax_filing', 'tax_payment_files') }}
    where _fivetran_deleted = false
)

select *
from final
