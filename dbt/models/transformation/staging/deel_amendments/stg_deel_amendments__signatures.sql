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
        "order" as signature_order,

        -- Booleans
        -- Removed from Source
        null::boolean as is_pending,

        -- Timestamps
        signed_at::timestamp_tz as signed_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_amendments_stream', 'signatures') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
