-- stg_deel_public_stream__termination_letters_live

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source']
  )
}}

with final as (
    select
        -- Primary Key
        id as termination_letter_id,

        -- IDs
        file_id,
        organization_id,
        client_id,
        signed_file_id,

        -- Strings
        signature_requirement_type,
        worker_signed_ip,
        client_signed_ip,
        client_signature,
        worker_signature,
        cancel_signature_reason,
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        worker_signed_at,
        updated_at,
        client_signed_at,
        created_at,
        flow_published_at

    from {{ source('deel_public_stream', 'termination_letters_live') }}
    where "_meta/op" != 'd'
)

select *
from final
