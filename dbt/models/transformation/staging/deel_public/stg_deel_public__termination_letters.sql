-- stg_deel_public__termination_letters.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        --IDs
        id as termination_letter_id,
        file_id,

        -- Strings
        cancel_signature_reason,
        signature_requirement_type,

        -- Numerics

        -- Booleans

        -- Timestamps
        client_signed_at,
        worker_signed_at,
        created_at,
        updated_at


    from
        {{ source('deel_public', 'termination_letters') }}
    where
        _fivetran_deleted = false
)

select *
from final
