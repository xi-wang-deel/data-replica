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
        client_signed_at::timestamp_tz as client_signed_at,
        contractor_signed_at::timestamp_tz as contractor_signed_at,
        last_reminded_to_sign_at::timestamp_tz as last_reminded_to_sign_at,
        rejected_at::timestamp_tz as rejected_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_public_stream', 'ndas') }}
    where "_meta/op" != 'd'
)

select *
from final
