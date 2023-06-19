-- stg_deel_public__ndas.sql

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
        id as nda_id,
        contract_id,


        -- Strings
        status,
        client_signature,
        contractor_signature,
        document_key,
        document_filename,
        rejection_reason,

        -- Numerics

        -- Booleans
        is_custom,

        -- Dates

        -- Timestamps
        client_signed_at,
        contractor_signed_at,
        last_reminded_to_sign_at,
        rejected_at,
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'ndas') }}
    where _fivetran_deleted = false
)

select *
from final
