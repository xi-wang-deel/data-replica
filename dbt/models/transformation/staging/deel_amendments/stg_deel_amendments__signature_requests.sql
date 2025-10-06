-- stg_deel_amendments__signature_requests.sql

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
        id as signature_request_id,

        -- Strings
        status,

        -- Numerics
        "order" as signature_order,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_amendments_stream', 'signature_requests') }}
    where "_meta/op" != 'd'
)

select *
from final
