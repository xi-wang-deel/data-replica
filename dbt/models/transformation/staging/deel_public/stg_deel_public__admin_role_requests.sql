-- stg_deel_public__admin_role_requests.sql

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
        id as admin_role_request_id,
        user_id,
        -- Strings
        status,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        expiration_date::timestamp_ntz as expiration_date,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at
        -- Semi-structured data

    from {{ source('deel_public_stream', 'admin_role_requests') }}
    where "_meta/op" != 'd'
)

select *
from final
