-- stg_deel_amendments__signatures.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_amendments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as signature_id,
        signature_request_id,
        profile_id,

        -- Strings
        profile_type,
        signature,
        invited_email,

        -- Numerics
        "ORDER" as signature_order,

        -- Booleans
        is_pending,

        -- Timestamps
        signed_at,
        created_at,
        updated_at

    from {{ source('deel_amendments', 'signatures') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
